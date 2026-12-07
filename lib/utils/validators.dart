/// Утиліти для валідації полів форм автентифікації та профілю
class Validators {
  Validators._();

  static final RegExp _emailRegExp = RegExp(
    r'^[\p{L}\p{N}\._%+-]+@[\p{L}\p{N}\.-]+\.[\p{L}]{2,}$',
    unicode: true,
  );

  /// Валідація імені (обов'язкове, щонайменше 2 символи)
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Введіть ім\'я.';
    }
    if (value.trim().length < 2) {
      return 'Ім\'я повинно містити щонайменше 2 символи.';
    }
    return null;
  }

  /// Валідація електронної пошти (обов'язкова, правильний формат)
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Введіть адресу електронної пошти.';
    }
    final trimmed = value.trim();
    if (!_emailRegExp.hasMatch(trimmed)) {
      return 'Введіть коректну адресу пошти (наприклад: user@example.com).';
    }
    return null;
  }

  /// Валідація пароля (обов'язковий, щонайменше 8 символів згідно з ЛР2 FR-1/FR-5)
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Введіть пароль.';
    }
    if (value.length < 8) {
      return 'Пароль повинен містити не менше 8 символів.';
    }
    return null;
  }

  /// Валідація підтвердження пароля
  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Повторіть пароль.';
    }
    if (value != password) {
      return 'Паролі не збігаються.';
    }
    return null;
  }

  /// Валідація нового пароля (повинен відрізнятися від поточного та бути мін. 8 символів)
  static String? validateNewPassword(String? value, String currentPassword) {
    final basicCheck = validatePassword(value);
    if (basicCheck != null) {
      return basicCheck;
    }
    if (value == currentPassword) {
      return 'Новий пароль повинен відрізнятися від поточного.';
    }
    return null;
  }

  /// Валідація URL фотографії профілю (повинен починатися з https://)
  static String? validatePhotoUrl(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Вкажіть посилання на фотографію.';
    }
    final trimmed = value.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !trimmed.startsWith('https://') || !uri.hasAuthority) {
      return 'Посилання повинно починатися з https:// та бути коректною адресою.';
    }
    return null;
  }
}
