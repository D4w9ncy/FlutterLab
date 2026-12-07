/// Події автентифікації користувача (ЛР5 BLoC)
abstract class AuthEvent {
  const AuthEvent();
}

/// Перевірка поточного статусу входу
class CheckAuthStatus extends AuthEvent {
  const CheckAuthStatus();
}

/// Подія входу за поштою та паролем
class LoginSubmitted extends AuthEvent {
  final String email;
  final String password;

  const LoginSubmitted({
    required this.email,
    required this.password,
  });
}

/// Подія входу через Google OAuth
class GoogleLoginSubmitted extends AuthEvent {
  const GoogleLoginSubmitted();
}

/// Подія реєстрації нового акаунта
class RegisterSubmitted extends AuthEvent {
  final String email;
  final String password;
  final String name;

  const RegisterSubmitted({
    required this.email,
    required this.password,
    required this.name,
  });
}

/// Подія скидання пароля через email
class PasswordResetSubmitted extends AuthEvent {
  final String email;

  const PasswordResetSubmitted({required this.email});
}

/// Подія виходу з акаунта
class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}
