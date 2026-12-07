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
import '../../core/widgets/secondary_button.dart';
import '../../utils/validators.dart';

/// Екран авторизації (Вхід) згідно з макетом "Вхід.png" із використанням BLoC (ЛР5)
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLogin(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _errorMessage = null);

    context.read<AuthBloc>().add(
          LoginSubmitted(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          ),
        );
  }

  void _onGoogleLogin(BuildContext context) {
    setState(() => _errorMessage = null);
    context.read<AuthBloc>().add(const GoogleLoginSubmitted());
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
                            'Вхід',
                            style: AppTypography.h1,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const Text(
                            'Раді бачити вас знову. Увійдіть до акаунта.',
                            style: AppTypography.subtitle,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.xxl),

                          // Поле електронної пошти
                          AppTextField(
                            label: 'Електронна пошта',
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            validator: Validators.validateEmail,
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          // Поле пароля
                          AppTextField(
                            label: 'Пароль',
                            controller: _passwordController,
                            isPassword: true,
                            validator: Validators.validatePassword,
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
                          const SizedBox(height: AppSpacing.xl),

                          // Кнопка "Увійти"
                          PrimaryButton(
                            label: 'Увійти',
                            isLoading: isLoading,
                            onPressed: isLoading ? null : () => _onLogin(context),
                          ),
                          const SizedBox(height: AppSpacing.xl),

                          // Розділювач "або"
                          Row(
                            children: [
                              const Expanded(child: Divider()),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                                child: Text(
                                  'або',
                                  style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                                ),
                              ),
                              const Expanded(child: Divider()),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xl),

                          // Кнопка "Увійти через Google"
                          SecondaryButton(
                            label: 'Увійти через Google',
                            isOutlined: true,
                            isFullWidth: true,
                            textColor: AppColors.textPrimary,
                            icon: _buildGoogleIcon(),
                            isLoading: isLoading,
                            onPressed: isLoading ? null : () => _onGoogleLogin(context),
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          // Посилання "Забули пароль?"
                          SecondaryButton(
                            label: 'Забули пароль?',
                            onPressed: isLoading
                                ? null
                                : () => context.go('/password-recovery'),
                          ),
                          const Divider(height: AppSpacing.xxl),

                          // Посилання "Створити акаунт"
                          SecondaryButton(
                            label: 'Створити акаунт',
                            onPressed: isLoading
                                ? null
                                : () => context.go('/register'),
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

  Widget _buildGoogleIcon() {
    return Container(
      width: 20,
      height: 20,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
      ),
      child: const Center(
        child: Text(
          'G',
          style: TextStyle(
            color: Color(0xFF4285F4),
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}
