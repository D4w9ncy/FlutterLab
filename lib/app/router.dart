import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/app_shell.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/password_recovery_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/categories/categories_screen.dart';
import '../features/home/home_screen.dart';
import '../features/profile/change_password_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/tasks/task_details_screen.dart';
import '../features/tasks/task_form_screen.dart';
import '../features/tasks/tasks_list_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>();

/// Слухач змін стану сеансу користувача для автоматичного оновлення маршрутизації
class _AuthChangeNotifier extends ChangeNotifier {
  _AuthChangeNotifier() {
    try {
      FirebaseAuth.instance.authStateChanges().listen((_) {
        notifyListeners();
      });
    } catch (_) {
      // Безпечний фолбек для середовищ без ініціалізованого Firebase (наприклад, у тестах)
    }
  }
}

final _AuthChangeNotifier _authNotifier = _AuthChangeNotifier();

NavigatorObserver? _getAnalyticsObserver() {
  try {
    return FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance);
  } catch (_) {
    return null;
  }
}

/// Конфігурація маршрутизації застосунку за допомогою go_router
final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/login',
  refreshListenable: _authNotifier,
  observers: [
    if (_getAnalyticsObserver() != null) _getAnalyticsObserver()!,
  ],
  redirect: (context, state) {
    try {
      final bool loggedIn = FirebaseAuth.instance.currentUser != null;
      final String path = state.uri.path;
      final bool isAuthPath = path == '/login' ||
          path == '/register' ||
          path == '/password-recovery';

      // Якщо користувач не увійшов у систему і намагається перейти на захищені сторінки
      if (!loggedIn && !isAuthPath) {
        return '/login';
      }

      // Якщо користувач уже авторизований і знаходиться на сторінці логіну/реєстрації
      if (loggedIn && isAuthPath) {
        return '/home';
      }
    } catch (_) {
      // Ігноруємо для тестових оточень
    }
    return null;
  },
  routes: [
    // Екрани авторизації (без бічної панелі навігації)
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/password-recovery',
      builder: (context, state) => const PasswordRecoveryScreen(),
    ),

    // Головний каркас із бічною навігаційною панеллю
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        return AppShell(state: state, child: child);
      },
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/tasks',
          builder: (context, state) => const TasksListScreen(),
          routes: [
            GoRoute(
              path: 'new',
              builder: (context, state) => const TaskFormScreen(),
            ),
            GoRoute(
              path: ':id',
              builder: (context, state) {
                final id = state.pathParameters['id'] ?? 'task-1';
                return TaskDetailsScreen(taskId: id);
              },
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (context, state) {
                    final id = state.pathParameters['id'];
                    return TaskFormScreen(taskId: id);
                  },
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/categories',
          builder: (context, state) => const CategoriesScreen(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
          routes: [
            GoRoute(
              path: 'change-password',
              builder: (context, state) => const ChangePasswordScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
