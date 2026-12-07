import 'package:firebase_auth/firebase_auth.dart';

/// Клас помилки автентифікації зі зрозумілим повідомленням для користувача
class AuthFailure implements Exception {
  final String message;
  final bool needsReauth;

  const AuthFailure(this.message, {this.needsReauth = false});

  @override
  String toString() => message;

  factory AuthFailure.fromException(dynamic exception) =>
      AuthFailure.fromFirebaseException(exception);

  /// Перетворення кодів FirebaseAuthException на локалізовані українські повідомлення
  factory AuthFailure.fromFirebaseException(dynamic exception) {
    if (exception is! FirebaseAuthException) {
      return const AuthFailure('Сталася несподівана помилка. Спробуйте пізніше.');
    }

    switch (exception.code) {
      case 'invalid-email':
        return const AuthFailure('Некоректний формат електронної пошти.');
      case 'user-not-found':
        return const AuthFailure('Користувача з такою електронною поштою не знайдено.');
      case 'wrong-password':
        return const AuthFailure('Невірний пароль.');
      case 'invalid-credential':
        return const AuthFailure('Невірні облікові дані або пароль.');
      case 'email-already-in-use':
        return const AuthFailure('Обліковий запис із такою поштою вже існує.');
      case 'weak-password':
        return const AuthFailure('Пароль занадто простий. Використовуйте щонайменше 8 символів.');
      case 'too-many-requests':
        return const AuthFailure('Забагато невдалих спроб. Будь ласка, спробуйте пізніше.');
      case 'network-request-failed':
        return const AuthFailure('Помилка мережі. Перевірте з\'єднання з інтернетом.');
      case 'requires-recent-login':
        return const AuthFailure(
          'Ця дія потребує повторного входу для захисту даних.',
          needsReauth: true,
        );
      case 'user-disabled':
        return const AuthFailure('Цей обліковий запис заблоковано.');
      case 'popup-closed-by-user':
        return const AuthFailure('Вікно входу Google було закрите до завершення авторизації.');
      case 'account-exists-with-different-credential':
        return const AuthFailure(
          'Обліковий запис уже існує з іншим методом входу. Увійдіть за допомогою попереднього способу.',
        );
      case 'operation-not-allowed':
        return const AuthFailure('Цей спосіб авторизації наразі вимкнено.');
      default:
        return const AuthFailure('Сталася несподівана помилка. Спробуйте пізніше.');
    }
  }
}
