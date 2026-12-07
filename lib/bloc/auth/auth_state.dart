import 'package:firebase_auth/firebase_auth.dart';

/// Стани авторизації користувача (ЛР5 BLoC)
abstract class AuthState {
  const AuthState();
}

/// Початковий стан
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Стан виконання асинхронного запиту (індикатор завантаження)
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Користувач успішно авторизований
class Authenticated extends AuthState {
  final User user;

  const Authenticated(this.user);
}

/// Користувач не авторизований
class Unauthenticated extends AuthState {
  const Unauthenticated();
}

/// Помилка автентифікації із локалізованим повідомленням
class AuthFailureState extends AuthState {
  final String message;

  const AuthFailureState(this.message);
}

/// Лист із посиланням для скидання пароля успішно надіслано
class PasswordResetSentSuccess extends AuthState {
  const PasswordResetSentSuccess();
}
