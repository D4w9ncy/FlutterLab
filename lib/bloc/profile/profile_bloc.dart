import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/preferences_repository.dart';
import '../../repositories/storage_repository.dart';
import '../../utils/auth_errors.dart';
import 'profile_event.dart';
import 'profile_state.dart';

/// BLoC керування даними профілю, завантаженням фото в Supabase Storage та налаштуваннями (ЛР5 + ЛР6)
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final AuthRepository _authRepository;
  final PreferencesRepository _preferencesRepository;
  final StorageRepository _storageRepository;

  ProfileBloc({
    AuthRepository? authRepository,
    PreferencesRepository? preferencesRepository,
    StorageRepository? storageRepository,
  })  : _authRepository = authRepository ?? AuthRepository.instance,
        _preferencesRepository = preferencesRepository ?? PreferencesRepository.instance,
        _storageRepository = storageRepository ?? StorageRepository.instance,
        super(const ProfileInitial()) {
    on<LoadProfileEvent>(_onLoadProfile);
    on<UpdateDisplayNameEvent>(_onUpdateDisplayName);
    on<UpdatePhotoUrlEvent>(_onUpdatePhotoUrl);
    on<UploadAvatarEvent>(_onUploadAvatar);
    on<ChangePasswordEvent>(_onChangePassword);
    on<ToggleNotificationsEvent>(_onToggleNotifications);
    on<ToggleDarkModeEvent>(_onToggleDarkMode);
  }

  Future<void> _onLoadProfile(LoadProfileEvent event, Emitter<ProfileState> emit) async {
    final user = _authRepository.currentUser;
    final notifications = await _preferencesRepository.getNotificationsEnabled();
    final darkMode = await _preferencesRepository.getDarkModeEnabled();

    // Аналітика відвідування профілю
    _authRepository.logProfileOpened();

    emit(ProfileLoaded(
      user: user,
      notificationsEnabled: notifications,
      darkModeEnabled: darkMode,
    ));
  }

  Future<void> _onUpdateDisplayName(UpdateDisplayNameEvent event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading(
      user: state.user,
      notificationsEnabled: state.notificationsEnabled,
      darkModeEnabled: state.darkModeEnabled,
    ));

    try {
      await _authRepository.updateDisplayName(event.name);
      final updatedUser = _authRepository.currentUser;
      emit(ProfileSuccess(
        message: 'Ім\'я успішно оновлено',
        user: updatedUser,
        notificationsEnabled: state.notificationsEnabled,
        darkModeEnabled: state.darkModeEnabled,
      ));
    } on AuthFailure catch (e) {
      emit(ProfileError(
        message: e.message,
        user: state.user,
        notificationsEnabled: state.notificationsEnabled,
        darkModeEnabled: state.darkModeEnabled,
      ));
    } catch (e) {
      final failure = AuthFailure.fromException(e);
      emit(ProfileError(
        message: failure.message,
        user: state.user,
        notificationsEnabled: state.notificationsEnabled,
        darkModeEnabled: state.darkModeEnabled,
      ));
    }
  }

  Future<void> _onUpdatePhotoUrl(UpdatePhotoUrlEvent event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading(
      user: state.user,
      notificationsEnabled: state.notificationsEnabled,
      darkModeEnabled: state.darkModeEnabled,
    ));

    try {
      await _authRepository.updatePhotoUrl(event.photoUrl);
      final updatedUser = _authRepository.currentUser;
      emit(ProfileSuccess(
        message: 'Аватарку успішно оновлено!',
        user: updatedUser,
        notificationsEnabled: state.notificationsEnabled,
        darkModeEnabled: state.darkModeEnabled,
      ));
    } on AuthFailure catch (e) {
      emit(ProfileError(
        message: e.message,
        user: state.user,
        notificationsEnabled: state.notificationsEnabled,
        darkModeEnabled: state.darkModeEnabled,
      ));
    } catch (_) {
      emit(ProfileError(
        message: 'Не вдалося оновити фотографію.',
        user: state.user,
        notificationsEnabled: state.notificationsEnabled,
        darkModeEnabled: state.darkModeEnabled,
      ));
    }
  }

  Future<void> _onUploadAvatar(UploadAvatarEvent event, Emitter<ProfileState> emit) async {
    final currentUser = _authRepository.currentUser;
    if (currentUser == null) {
      emit(ProfileError(
        message: 'Користувач не авторизований.',
        user: state.user,
        notificationsEnabled: state.notificationsEnabled,
        darkModeEnabled: state.darkModeEnabled,
      ));
      return;
    }

    emit(ProfileLoading(
      user: state.user,
      notificationsEnabled: state.notificationsEnabled,
      darkModeEnabled: state.darkModeEnabled,
    ));

    try {
      final publicUrl = await _storageRepository.uploadAvatar(
        bytes: event.bytes,
        fileName: event.fileName,
        userId: currentUser.uid,
      );
      await _authRepository.updatePhotoUrl(publicUrl);
      final updatedUser = _authRepository.currentUser;
      emit(ProfileSuccess(
        message: 'Фото профілю успішно завантажено та оновлено!',
        user: updatedUser,
        notificationsEnabled: state.notificationsEnabled,
        darkModeEnabled: state.darkModeEnabled,
      ));
    } on StorageValidationException catch (e) {
      emit(ProfileError(
        message: e.message,
        user: state.user,
        notificationsEnabled: state.notificationsEnabled,
        darkModeEnabled: state.darkModeEnabled,
      ));
    } on AuthFailure catch (e) {
      emit(ProfileError(
        message: e.message,
        user: state.user,
        notificationsEnabled: state.notificationsEnabled,
        darkModeEnabled: state.darkModeEnabled,
      ));
    } catch (_) {
      emit(ProfileError(
        message: 'Не вдалося завантажити фото у хмарне сховище.',
        user: state.user,
        notificationsEnabled: state.notificationsEnabled,
        darkModeEnabled: state.darkModeEnabled,
      ));
    }
  }

  Future<void> _onChangePassword(ChangePasswordEvent event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading(
      user: state.user,
      notificationsEnabled: state.notificationsEnabled,
      darkModeEnabled: state.darkModeEnabled,
    ));

    try {
      await _authRepository.changePassword(
        currentPassword: event.currentPassword,
        newPassword: event.newPassword,
      );
      emit(ProfileSuccess(
        message: 'Пароль успішно змінено',
        user: state.user,
        notificationsEnabled: state.notificationsEnabled,
        darkModeEnabled: state.darkModeEnabled,
      ));
    } on AuthFailure catch (e) {
      emit(ProfileError(
        message: e.message,
        user: state.user,
        notificationsEnabled: state.notificationsEnabled,
        darkModeEnabled: state.darkModeEnabled,
      ));
    } catch (e) {
      final failure = AuthFailure.fromException(e);
      emit(ProfileError(
        message: failure.message,
        user: state.user,
        notificationsEnabled: state.notificationsEnabled,
        darkModeEnabled: state.darkModeEnabled,
      ));
    }
  }

  Future<void> _onToggleNotifications(ToggleNotificationsEvent event, Emitter<ProfileState> emit) async {
    await _preferencesRepository.setNotificationsEnabled(event.enabled);
    emit(ProfileLoaded(
      user: state.user,
      notificationsEnabled: event.enabled,
      darkModeEnabled: state.darkModeEnabled,
    ));
  }

  Future<void> _onToggleDarkMode(ToggleDarkModeEvent event, Emitter<ProfileState> emit) async {
    await _preferencesRepository.setDarkModeEnabled(event.enabled);
    emit(ProfileLoaded(
      user: state.user,
      notificationsEnabled: state.notificationsEnabled,
      darkModeEnabled: event.enabled,
    ));
  }
}
