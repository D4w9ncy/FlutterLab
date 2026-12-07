import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/profile/profile_bloc.dart';
import '../../bloc/profile/profile_event.dart';
import '../../bloc/profile/profile_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/secondary_button.dart';
import '../../utils/validators.dart';

/// Екран заміни пароля згідно з макетом "Заміна пароля.png" із використанням BLoC (ЛР5)
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onSave(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _errorMessage = null);

    context.read<ProfileBloc>().add(
          ChangePasswordEvent(
            currentPassword: _currentPasswordController.text,
            newPassword: _newPasswordController.text,
          ),
        );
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
          context.go('/profile');
        } else if (state is ProfileError) {
          setState(() {
            _errorMessage = state.message;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final bool isLoading = state is ProfileLoading;

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxxl,
            vertical: AppSpacing.xxl,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Кнопка навігації назад
                  InkWell(
                    onTap: isLoading ? null : () => context.go('/profile'),
                    borderRadius: AppSpacing.borderRadiusPill,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm,
                        horizontal: AppSpacing.xs,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.arrow_back,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            'До профілю',
                            style: AppTypography.button.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Картка форми заміни пароля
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
                          // Іконка замка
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
                          const SizedBox(height: AppSpacing.lg),

                          // Заголовок та підзаголовок
                          const Text(
                            'Заміна пароля',
                            style: AppTypography.h1,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          const Text(
                            'Введіть поточний пароль і створіть новий для свого акаунта.',
                            style: AppTypography.subtitle,
                          ),
                          const SizedBox(height: AppSpacing.xxl),

                          // Поточний пароль
                          AppTextField(
                            label: 'Поточний пароль',
                            controller: _currentPasswordController,
                            isPassword: true,
                            validator: Validators.validatePassword,
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          // Новий пароль
                          AppTextField(
                            label: 'Новий пароль',
                            controller: _newPasswordController,
                            isPassword: true,
                            helperText: 'Не менше 6 символів.',
                            validator: (val) => Validators.validateNewPassword(
                              val,
                              _currentPasswordController.text,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          // Підтвердження нового пароля
                          AppTextField(
                            label: 'Підтвердження нового пароля',
                            controller: _confirmPasswordController,
                            isPassword: true,
                            validator: (val) => Validators.validateConfirmPassword(
                              val,
                              _newPasswordController.text,
                            ),
                          ),
                          if (_errorMessage != null) ...[
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              _errorMessage!,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.error,
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.xxl),

                          // Кнопки дій
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              SecondaryButton(
                                label: 'Скасувати',
                                textColor: AppColors.primary,
                                onPressed: isLoading ? null : () => context.go('/profile'),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              PrimaryButton(
                                label: 'Змінити',
                                isFullWidth: false,
                                isLoading: isLoading,
                                onPressed: isLoading ? null : () => _onSave(context),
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
