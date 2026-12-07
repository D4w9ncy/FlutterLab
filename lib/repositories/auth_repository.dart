import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../utils/auth_errors.dart';

/// Єдиний репозиторій для взаємодії із Firebase Authentication, Firebase Analytics та профілем у Firestore
class AuthRepository {
  FirebaseAuth? _authInstance;
  FirebaseAnalytics? _analyticsInstance;
  FirebaseFirestore? _firestoreInstance;
  late final ValueNotifier<User?> userNotifier;

  FirebaseAuth get _auth => _authInstance ??= FirebaseAuth.instance;
  FirebaseAnalytics get _analytics => _analyticsInstance ??= FirebaseAnalytics.instance;
  FirebaseFirestore get _firestore => _firestoreInstance ??= FirebaseFirestore.instance;

  AuthRepository({
    FirebaseAuth? auth,
    FirebaseAnalytics? analytics,
    FirebaseFirestore? firestore,
  })  : _authInstance = auth,
        _analyticsInstance = analytics,
        _firestoreInstance = firestore {
    try {
      userNotifier = ValueNotifier<User?>(_auth.currentUser);
      _auth.userChanges().listen((user) {
        userNotifier.value = user;
      });
    } catch (_) {
      userNotifier = ValueNotifier<User?>(null);
    }
  }

  static final AuthRepository instance = AuthRepository();

  /// Потік відстеження зміни стану автентифікації користувача
  Stream<User?> authStateChanges() {
    try {
      return _auth.authStateChanges();
    } catch (_) {
      return const Stream.empty();
    }
  }

  /// Потік відстеження повних змін користувача (профіль, токен, вхід/вихід)
  Stream<User?> userChanges() {
    try {
      return _auth.userChanges();
    } catch (_) {
      return const Stream.empty();
    }
  }

  /// Поточний авторизований користувач Firebase
  User? get currentUser {
    try {
      return _auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  /// Реєстрація нового користувача за email і паролем із встановленням імені
  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user;
      if (user != null) {
        await user.updateDisplayName(name.trim());
        await user.reload();
        await _syncUserToFirestore(_auth.currentUser ?? user);
      }

      await _analytics.logSignUp(signUpMethod: 'email');
      userNotifier.value = _auth.currentUser;
      return credential;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromFirebaseException(e);
    } catch (_) {
      throw const AuthFailure('Не вдалося зареєструватися. Спробуйте пізніше.');
    }
  }

  /// Вхід користувача за email і паролем
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      await _analytics.logLogin(loginMethod: 'email');
      userNotifier.value = _auth.currentUser;
      return credential;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromFirebaseException(e);
    } catch (_) {
      throw const AuthFailure('Не вдалося увійти. Спробуйте пізніше.');
    }
  }

  /// Вхід через Google OAuth для Web (signInWithPopup)
  Future<UserCredential> signInWithGoogle() async {
    try {
      final GoogleAuthProvider googleProvider = GoogleAuthProvider();
      googleProvider.addScope('email');
      googleProvider.addScope('profile');

      final credential = await _auth.signInWithPopup(googleProvider);
      if (credential.user != null) {
        await _syncUserToFirestore(credential.user!);
      }
      await _analytics.logLogin(loginMethod: 'google');
      userNotifier.value = _auth.currentUser;
      return credential;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'account-exists-with-different-credential') {
        throw const AuthFailure(
          'Обліковий запис із такою поштою вже існує через інший спосіб входу. '
          'Увійдіть за допомогою пароля або первинного способу.',
        );
      }
      throw AuthFailure.fromFirebaseException(e);
    } catch (_) {
      throw const AuthFailure('Помилка авторизації через Google.');
    }
  }

  /// Вихід користувача з поточного сеансу
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      userNotifier.value = null;
    } catch (_) {
      throw const AuthFailure('Не вдалося вийти з облікового запису.');
    }
  }

  /// Відновлення пароля: надсилання листа на електронну пошту
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromFirebaseException(e);
    } catch (_) {
      throw const AuthFailure('Не вдалося надіслати лист для відновлення пароля.');
    }
  }

  /// Оновлення імені користувача в профілі
  Future<void> updateDisplayName(String name) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure('Користувач не авторизований.');
    }
    try {
      await user.updateDisplayName(name.trim());
      await user.reload();
      final updated = _auth.currentUser;
      if (updated != null) {
        await _syncUserToFirestore(updated);
      }
      userNotifier.value = updated;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromFirebaseException(e);
    } catch (_) {
      throw const AuthFailure('Не вдалося оновити ім\'я користувача.');
    }
  }

  /// Оновлення URL-посилання на фотографію профілю
  Future<void> updatePhotoUrl(String photoUrl) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure('Користувач не авторизований.');
    }
    try {
      await user.updatePhotoURL(photoUrl.trim());
      await user.reload();
      final updated = _auth.currentUser;
      if (updated != null) {
        await _syncUserToFirestore(updated);
      }
      userNotifier.value = updated;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromFirebaseException(e);
    } catch (_) {
      throw const AuthFailure('Не вдалося оновити фотографію профілю.');
    }
  }

  /// Повторна автентифікація користувача поточним паролем
  Future<void> reauthenticate(String currentPassword) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw const AuthFailure('Користувач не авторизований.');
    }
    try {
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromFirebaseException(e);
    } catch (_) {
      throw const AuthFailure('Помилка повторного підтвердження особи.');
    }
  }

  /// Зміна пароля з попередньою перевіркою поточного пароля (reauthentication)
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure('Користувач не авторизований.');
    }
    try {
      // Підтверджуємо поточний пароль для запобігання requires-recent-login
      await reauthenticate(currentPassword);
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromFirebaseException(e);
    } catch (e) {
      if (e is AuthFailure) rethrow;
      throw const AuthFailure('Не вдалося змінити пароль.');
    }
  }

  /// Синхронізація профілю користувача з колекцією `users` у Cloud Firestore (ЛР6)
  Future<void> _syncUserToFirestore(User user) async {
    try {
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'name': user.displayName ?? '',
        'email': user.email ?? '',
        'photoUrl': user.photoURL ?? '',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {
      // Не блокуємо авторизацію, якщо Firestore тимчасово недоступний
    }
  }

  /// Фіксація події відкриття екрана профілю у Firebase Analytics
  Future<void> logProfileOpened() async {
    try {
      await _analytics.logEvent(name: 'profile_opened');
    } catch (_) {
      // Ігноруємо помилки аналітики, щоб не блокувати UI
    }
  }
}

