import 'package:firebase_auth/firebase_auth.dart';

/// Стани профілю користувача (ЛР5 BLoC)
abstract class ProfileState {
  final User? user;
  final bool notificationsEnabled;
  final bool darkModeEnabled;

  const ProfileState({
    this.user,
    this.notificationsEnabled = true,
    this.darkModeEnabled = false,
  });
}

/// Початковий стан
class ProfileInitial extends ProfileState {
  const ProfileInitial()
      : super(user: null, notificationsEnabled: true, darkModeEnabled: false);
}

/// Стан виконання операції (оновлення, збереження)
class ProfileLoading extends ProfileState {
  const ProfileLoading({
    super.user,
    super.notificationsEnabled,
    super.darkModeEnabled,
  });
}

/// Профіль та налаштування успішно завантажені
class ProfileLoaded extends ProfileState {
  const ProfileLoaded({
    required super.user,
    required super.notificationsEnabled,
    required super.darkModeEnabled,
  });
}

/// Успішне завершення операції оновлення даних
class ProfileSuccess extends ProfileState {
  final String message;

  const ProfileSuccess({
    required this.message,
    required super.user,
    required super.notificationsEnabled,
    required super.darkModeEnabled,
  });
}

/// Помилка під час оновлення профілю або налаштувань
class ProfileError extends ProfileState {
  final String message;

  const ProfileError({
    required this.message,
    required super.user,
    required super.notificationsEnabled,
    required super.darkModeEnabled,
  });
}
