import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_event.dart';
import '../../bloc/auth/auth_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/primary_button.dart';
import '../../utils/validators.dart';

/// Екран реєстрації згідно з макетом "Реєстрація.png" із використанням BLoC (ЛР5)
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onRegister(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _errorMessage = null);

    context.read<AuthBloc>().add(
          RegisterSubmitted(
            email: _emailController.text.trim(),
            password: _passwordController.text,
            name: _nameController.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xxl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.xxxl),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppSpacing.borderRadiusXl,
                  border: Border.all(color: AppColors.borderLight),
                  boxShadow: AppSpacing.cardShadow,
                ),
                child: BlocConsumer<AuthBloc, AuthState>(
                  listener: (context, state) {
                    if (state is Authenticated) {
                      context.go('/home');
                    } else if (state is AuthFailureState) {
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
                    final bool isLoading = state is AuthLoading;

                    return Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Логотип та назва
                          const Center(
                            child: AppLogo(
                              iconSize: 42,
                              isHorizontal: true,
                              showText: true,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxl),

                          // Заголовок та підзаголовок
                          const Text(
                            'Реєстрація',
                            style: AppTypography.h1,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const Text(
                            'Створіть акаунт для спокійнішого побуту.',
                            style: AppTypography.subtitle,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.xxl),

                          // Поле імені
                          AppTextField(
                            label: 'Ім\'я',
                            hintText: 'Ваше ім\'я',
                            controller: _nameController,
                            validator: Validators.validateName,
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          // Поле електронної пошти
                          AppTextField(
                            label: 'Електронна пошта',
                            hintText: 'ім\'я@пошта.укр',
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            validator: Validators.validateEmail,
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          // Поле пароля
                          AppTextField(
                            label: 'Пароль',
                            hintText: 'Створіть пароль',
                            controller: _passwordController,
                            isPassword: true,
                            helperText: 'Не менше 6 символів',
                            validator: Validators.validatePassword,
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          // Поле підтвердження пароля
                          AppTextField(
                            label: 'Підтвердження пароля',
                            hintText: 'Повторіть пароль',
                            controller: _confirmPasswordController,
                            isPassword: true,
                            validator: (val) => Validators.validateConfirmPassword(
                              val,
                              _passwordController.text,
                            ),
                          ),
                          if (_errorMessage != null) ...[
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              _errorMessage!,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.error,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                          const SizedBox(height: AppSpacing.xxl),

                          // Кнопка "Зареєструватися"
                          PrimaryButton(
                            label: 'Зареєструватися',
                            isLoading: isLoading,
                            onPressed: isLoading ? null : () => _onRegister(context),
                          ),
                          const SizedBox(height: AppSpacing.xl),

                          // Посилання на вхід
                          InkWell(
                            onTap: isLoading ? null : () => context.go('/login'),
                            borderRadius: AppSpacing.borderRadiusPill,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Вже є акаунт? ',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    'Увійти',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Зворотний зв\'язок')),
          );
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        mini: true,
        tooltip: 'Зворотний зв\'язок',
        child: const Icon(Icons.chat_bubble_outline, size: 20),
      ),
    );
  }
}
