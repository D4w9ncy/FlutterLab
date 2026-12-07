import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_event.dart';
import '../../bloc/profile/profile_bloc.dart';
import '../../bloc/profile/profile_event.dart';
import '../../bloc/profile/profile_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/secondary_button.dart';
import '../../repositories/storage_repository.dart';
import '../../utils/validators.dart';

/// Екран профілю користувача згідно з макетом "Профіль.png" із використанням BLoC та SharedPreferences (ЛР5)
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    final profileState = context.read<ProfileBloc>().state;
    _nameController = TextEditingController(text: profileState.user?.displayName ?? '');
    _emailController = TextEditingController(text: profileState.user?.email ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  String _getUserInitials(String? displayName, String? email) {
    final name = displayName?.trim() ?? '';
    if (name.isNotEmpty) {
      final parts = name.split(RegExp(r'\s+'));
      if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
        return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      }
      return name[0].toUpperCase();
    }
    final mail = email ?? '';
    if (mail.isNotEmpty) {
      return mail[0].toUpperCase();
    }
    return 'U';
  }

  void _onSave(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    context.read<ProfileBloc>().add(
          UpdateDisplayNameEvent(_nameController.text.trim()),
        );
  }

  Future<void> _showChangeAvatarDialog(BuildContext context, String? currentPhotoUrl) async {
    final ImagePicker picker = ImagePicker();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        Uint8List? selectedBytes;
        String? selectedFileName;
        String? dialogError;

        Future<void> pickImage(StateSetter setDialogState) async {
          try {
            final XFile? file = await picker.pickImage(source: ImageSource.gallery);
            if (file == null) return;

            final lowerName = file.name.toLowerCase();
            final isValidFormat = lowerName.endsWith('.jpg') ||
                lowerName.endsWith('.jpeg') ||
                lowerName.endsWith('.png');
            if (!isValidFormat) {
              setDialogState(() {
                dialogError = 'Непідтримуваний формат. Оберіть JPG або PNG.';
                selectedBytes = null;
                selectedFileName = null;
              });
              return;
            }

            final bytes = await file.readAsBytes();
            if (bytes.lengthInBytes > StorageRepository.maxAvatarSizeBytes) {
              setDialogState(() {
                dialogError = 'Розмір файлу перевищує 2 МБ.';
                selectedBytes = null;
                selectedFileName = null;
              });
              return;
            }

            setDialogState(() {
              selectedBytes = bytes;
              selectedFileName = file.name;
              dialogError = null;
            });
          } catch (_) {
            setDialogState(() {
              dialogError = 'Не вдалося прочитати вибраний файл.';
            });
          }
        }

        return StatefulBuilder(
          builder: (_, setDialogState) {
            final hasCurrentPhoto =
                currentPhotoUrl != null && currentPhotoUrl.trim().startsWith('https://');

            return Dialog(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: AppSpacing.borderRadiusLg,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xxl),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Фото профілю',
                              style: AppTypography.h2,
                            ),
                            IconButton(
                              onPressed: () => Navigator.of(dialogContext).pop(),
                              icon: const Icon(Icons.close, size: 20),
                              splashRadius: 20,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        const Text(
                          'Оберіть зображення у форматі JPG або PNG (до 2 МБ) для завантаження у Supabase Storage.',
                          style: AppTypography.subtitle,
                        ),
                        const SizedBox(height: AppSpacing.xl),

                        // Прев'ю обраного або поточного фото
                        Center(
                          child: Container(
                            width: 112,
                            height: 112,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.primary, width: 3),
                              boxShadow: AppSpacing.cardShadow,
                            ),
                            child: ClipOval(
                              child: selectedBytes != null
                                  ? Image.memory(
                                      selectedBytes!,
                                      fit: BoxFit.cover,
                                    )
                                  : hasCurrentPhoto
                                      ? Image.network(
                                          currentPhotoUrl.trim(),
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) => Container(
                                            color: AppColors.primaryContainer,
                                            child: const Icon(
                                              Icons.person_outline,
                                              color: AppColors.primary,
                                              size: 40,
                                            ),
                                          ),
                                        )
                                      : Container(
                                          color: AppColors.primaryContainer,
                                          child: const Icon(
                                            Icons.person_outline,
                                            color: AppColors.primary,
                                            size: 40,
                                          ),
                                        ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),

                        OutlinedButton.icon(
                          onPressed: () => pickImage(setDialogState),
                          icon: const Icon(Icons.upload_file_outlined, size: 18),
                          label: Text(
                            selectedFileName ?? 'Обрати файл (JPG / PNG)',
                            overflow: TextOverflow.ellipsis,
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                              vertical: AppSpacing.md,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: AppSpacing.borderRadiusPill,
                            ),
                          ),
                        ),

                        if (dialogError != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            dialogError!,
                            style: AppTypography.bodySmall.copyWith(color: AppColors.error),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.xl),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            SecondaryButton(
                              label: 'Скасувати',
                              textColor: AppColors.textSecondary,
                              onPressed: () => Navigator.of(dialogContext).pop(),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            PrimaryButton(
                              label: 'Завантажити',
                              isFullWidth: false,
                              onPressed: selectedBytes == null || selectedFileName == null
                                  ? null
                                  : () {
                                      context.read<ProfileBloc>().add(
                                            UploadAvatarEvent(
                                              bytes: selectedBytes!,
                                              fileName: selectedFileName!,
                                            ),
                                          );
                                      Navigator.of(dialogContext).pop();
                                    },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _onLogout(BuildContext context) {
    context.read<AuthBloc>().add(const LogoutRequested());
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state is ProfileSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.primary,
            ),
          );
        } else if (state is ProfileError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final user = state.user;
        final bool isLoading = state is ProfileLoading;
        final String displayName = (user?.displayName != null && user!.displayName!.trim().isNotEmpty)
            ? user.displayName!.trim()
            : (user?.email ?? 'Користувач');
        final photoUrl = user?.photoURL;
        final bool hasPhoto = photoUrl != null && photoUrl.trim().startsWith('https://');

        // Оновлюємо поля якщо вони не редагуються зараз
        if (_nameController.text.isEmpty && user?.displayName != null) {
          _nameController.text = user!.displayName!;
        }
        if (_emailController.text.isEmpty && user?.email != null) {
          _emailController.text = user!.email!;
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxxl,
            vertical: AppSpacing.xxl,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Заголовок сторінки
                  const Text(
                    'Профіль',
                    style: AppTypography.h1,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(
                    'Ваші особисті дані та налаштування акаунта.',
                    style: AppTypography.subtitle,
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Картка налаштувань профілю
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.xxxl),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppSpacing.borderRadiusLg,
                      border: Border.all(color: AppColors.borderLight),
                      boxShadow: AppSpacing.cardShadow,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Секція: Особисті дані з аватаром
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final bool isWide = constraints.maxWidth >= 600;

                              final Widget avatarSection = Column(
                                children: [
                                  CircleAvatar(
                                    radius: 46,
                                    backgroundColor: AppColors.primaryContainer,
                                    foregroundImage: hasPhoto ? NetworkImage(photoUrl.trim()) : null,
                                    onForegroundImageError: hasPhoto ? (e, s) {} : null,
                                    child: Text(
                                      _getUserInitials(user?.displayName, user?.email),
                                      style: const TextStyle(
                                        fontSize: 38,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  TextButton.icon(
                                    onPressed: () => _showChangeAvatarDialog(context, photoUrl),
                                    icon: const Icon(
                                      Icons.camera_alt_outlined,
                                      size: 18,
                                      color: AppColors.primary,
                                    ),
                                    label: Text(
                                      'Змінити фото',
                                      style: AppTypography.bodySmall.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    displayName,
                                    style: AppTypography.h3,
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              );

                              final Widget formSection = Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Особисті дані',
                                    style: AppTypography.h3,
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  AppTextField(
                                    label: 'Ім\'я',
                                    controller: _nameController,
                                    validator: Validators.validateName,
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  AppTextField(
                                    label: 'Електронна пошта',
                                    controller: _emailController,
                                    readOnly: true,
                                    enabled: false,
                                    suffixIcon: const Icon(Icons.lock_outline, size: 20),
                                    helperText: 'Електронну пошту не можна змінити.',
                                  ),
                                  const SizedBox(height: AppSpacing.xl),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: PrimaryButton(
                                      label: 'Зберегти',
                                      isFullWidth: false,
                                      isLoading: isLoading,
                                      onPressed: isLoading ? null : () => _onSave(context),
                                    ),
                                  ),
                                ],
                              );

                              if (isWide) {
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(width: 180, child: avatarSection),
                                    const SizedBox(width: AppSpacing.xxxl),
                                    Expanded(child: formSection),
                                  ],
                                );
                              }

                              return Column(
                                children: [
                                  avatarSection,
                                  const SizedBox(height: AppSpacing.xxl),
                                  formSection,
                                ],
                              );
                            },
                          ),

                          const SizedBox(height: AppSpacing.xxl),
                          const Divider(),
                          const SizedBox(height: AppSpacing.xxl),

                          // Секція: Налаштування застосунку (SharedPreferences - ЛР5 Завдання 4)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryContainer,
                                      borderRadius: AppSpacing.borderRadiusMd,
                                    ),
                                    child: const Icon(
                                      Icons.tune,
                                      color: AppColors.primary,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.lg),
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Локальні налаштування (SharedPreferences)',
                                          style: AppTypography.h3,
                                        ),
                                        SizedBox(height: AppSpacing.xs),
                                        Text(
                                          'Параметри, що зберігаються в локальному сховищі пристрою.',
                                          style: AppTypography.subtitle,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              SwitchListTile(
                                value: state.notificationsEnabled,
                                activeThumbColor: AppColors.primary,
                                contentPadding: EdgeInsets.zero,
                                title: const Text(
                                  'Сповіщення про наближення дедлайнів',
                                  style: AppTypography.bodyMedium,
                                ),
                                subtitle: Text(
                                  'Нагадувати про домашні справи перед настанням строку',
                                  style: AppTypography.bodySmall,
                                ),
                                onChanged: (val) {
                                  context.read<ProfileBloc>().add(
                                        ToggleNotificationsEvent(val),
                                      );
                                },
                              ),
                              SwitchListTile(
                                value: state.darkModeEnabled,
                                activeThumbColor: AppColors.primary,
                                contentPadding: EdgeInsets.zero,
                                title: const Text(
                                  'Темна тема оформлення (експериментально)',
                                  style: AppTypography.bodyMedium,
                                ),
                                subtitle: Text(
                                  'Збереження вибору теми в SharedPreferences',
                                  style: AppTypography.bodySmall,
                                ),
                                onChanged: (val) {
                                  context.read<ProfileBloc>().add(
                                        ToggleDarkModeEvent(val),
                                      );
                                },
                              ),
                            ],
                          ),

                          const SizedBox(height: AppSpacing.xxl),
                          const Divider(),
                          const SizedBox(height: AppSpacing.xxl),

                          // Секція: Безпека акаунта
                          Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryContainer,
                                  borderRadius: AppSpacing.borderRadiusMd,
                                ),
                                child: const Icon(
                                  Icons.lock_outline,
                                  color: AppColors.primary,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.lg),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Безпека акаунта',
                                      style: AppTypography.h3,
                                    ),
                                    SizedBox(height: AppSpacing.xs),
                                    Text(
                                      'Оновіть пароль, щоб захистити свої дані.',
                                      style: AppTypography.subtitle,
                                    ),
                                  ],
                                ),
                              ),
                              SecondaryButton(
                                label: 'Змінити пароль',
                                textColor: AppColors.primary,
                                onPressed: () => context.go('/profile/change-password'),
                              ),
                            ],
                          ),

                          const SizedBox(height: AppSpacing.xxl),
                          const Divider(),
                          const SizedBox(height: AppSpacing.xxl),

                          // Секція: Вихід з акаунта
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Вийти з акаунта на цьому пристрої.',
                                style: AppTypography.bodySmall,
                              ),
                              SecondaryButton(
                                label: 'Вийти',
                                isOutlined: true,
                                icon: const Icon(Icons.logout, size: 18, color: AppColors.primary),
                                textColor: AppColors.primary,
                                onPressed: () => _onLogout(context),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
