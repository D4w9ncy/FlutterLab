import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repositories/auth_repository.dart';
import '../../utils/auth_errors.dart';
import 'auth_event.dart';
import 'auth_state.dart';

/// BLoC керування станом авторизації та реєстрації (ЛР5)
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository.instance,
        super(const AuthInitial()) {
    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<LoginSubmitted>(_onLoginSubmitted);
    on<GoogleLoginSubmitted>(_onGoogleLoginSubmitted);
    on<RegisterSubmitted>(_onRegisterSubmitted);
    on<PasswordResetSubmitted>(_onPasswordResetSubmitted);
    on<LogoutRequested>(_onLogoutRequested);
  }

  void _onCheckAuthStatus(CheckAuthStatus event, Emitter<AuthState> emit) {
    final user = _authRepository.currentUser;
    if (user != null) {
      emit(Authenticated(user));
    } else {
      emit(const Unauthenticated());
    }
  }

  Future<void> _onLoginSubmitted(LoginSubmitted event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final credential = await _authRepository.signIn(
        email: event.email,
        password: event.password,
      );
      final user = credential.user ?? _authRepository.currentUser;
      if (user != null) {
        emit(Authenticated(user));
      } else {
        emit(const AuthFailureState('Не вдалося отримати дані користувача.'));
      }
    } on AuthFailure catch (e) {
      emit(AuthFailureState(e.message));
    } catch (e) {
      final failure = AuthFailure.fromException(e);
      emit(AuthFailureState(failure.message));
    }
  }

  Future<void> _onGoogleLoginSubmitted(GoogleLoginSubmitted event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final credential = await _authRepository.signInWithGoogle();
      final user = credential.user ?? _authRepository.currentUser;
      if (user != null) {
        emit(Authenticated(user));
      } else {
        emit(const AuthFailureState('Не вдалося увійти через Google.'));
      }
    } on AuthFailure catch (e) {
      emit(AuthFailureState(e.message));
    } catch (e) {
      final failure = AuthFailure.fromException(e);
      emit(AuthFailureState(failure.message));
    }
  }

  Future<void> _onRegisterSubmitted(RegisterSubmitted event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final credential = await _authRepository.signUp(
        email: event.email,
        password: event.password,
        name: event.name,
      );
      final user = credential.user ?? _authRepository.currentUser;
      if (user != null) {
        emit(Authenticated(user));
      } else {
        emit(const AuthFailureState('Не вдалося завершити реєстрацію.'));
      }
    } on AuthFailure catch (e) {
      emit(AuthFailureState(e.message));
    } catch (e) {
      final failure = AuthFailure.fromException(e);
      emit(AuthFailureState(failure.message));
    }
  }

  Future<void> _onPasswordResetSubmitted(PasswordResetSubmitted event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      await _authRepository.resetPassword(event.email);
      emit(const PasswordResetSentSuccess());
    } on AuthFailure catch (e) {
      emit(AuthFailureState(e.message));
    } catch (e) {
      final failure = AuthFailure.fromException(e);
      emit(AuthFailureState(failure.message));
    }
  }

  Future<void> _onLogoutRequested(LogoutRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      await _authRepository.signOut();
      emit(const Unauthenticated());
    } catch (_) {
      emit(const AuthFailureState('Не вдалося вийти з облікового запису.'));
    }
  }
}
