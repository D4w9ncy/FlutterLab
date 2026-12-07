import 'dart:typed_data';

/// Події керування профілем та налаштуваннями користувача (ЛР5 + ЛР6 BLoC)
abstract class ProfileEvent {
  const ProfileEvent();
}

/// Завантаження даних профілю та налаштувань
class LoadProfileEvent extends ProfileEvent {
  const LoadProfileEvent();
}

/// Оновлення імені користувача
class UpdateDisplayNameEvent extends ProfileEvent {
  final String name;

  const UpdateDisplayNameEvent(this.name);
}

/// Оновлення фотографії / аватарки за URL
class UpdatePhotoUrlEvent extends ProfileEvent {
  final String photoUrl;

  const UpdatePhotoUrlEvent(this.photoUrl);
}

/// Завантаження файлу фотографії профілю в Supabase Storage (ЛР6, FR-6)
class UploadAvatarEvent extends ProfileEvent {
  final Uint8List bytes;
  final String fileName;

  const UploadAvatarEvent({
    required this.bytes,
    required this.fileName,
  });
}

/// Зміна пароля
class ChangePasswordEvent extends ProfileEvent {
  final String currentPassword;
  final String newPassword;

  const ChangePasswordEvent({
    required this.currentPassword,
    required this.newPassword,
  });
}

/// Перемикання сповіщень (збереження в SharedPreferences)
class ToggleNotificationsEvent extends ProfileEvent {
  final bool enabled;

  const ToggleNotificationsEvent(this.enabled);
}

/// Перемикання темного режиму (збереження в SharedPreferences)
class ToggleDarkModeEvent extends ProfileEvent {
  final bool enabled;

  const ToggleDarkModeEvent(this.enabled);
}
