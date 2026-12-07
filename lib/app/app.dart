import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/auth/auth_state.dart';
import '../bloc/categories/categories_bloc.dart';
import '../bloc/categories/categories_event.dart';
import '../bloc/profile/profile_bloc.dart';
import '../bloc/profile/profile_event.dart';
import '../bloc/tasks/tasks_bloc.dart';
import '../bloc/tasks/tasks_event.dart';
import '../core/config/app_config.dart';
import '../core/theme/app_theme.dart';
import '../repositories/auth_repository.dart';
import '../repositories/preferences_repository.dart';
import '../repositories/storage_repository.dart';
import '../repositories/tasks_repository.dart';
import 'router.dart';

/// Головний віджет додатку з підключенням BLoC, Firestore та Supabase Storage (ЛР5 + ЛР6)
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<PreferencesRepository>(
          create: (_) => PreferencesRepository.instance,
        ),
        RepositoryProvider<AuthRepository>(
          create: (_) => AuthRepository.instance,
        ),
        RepositoryProvider<TasksRepository>(
          create: (_) => TasksRepository.instance,
        ),
        RepositoryProvider<StorageRepository>(
          create: (_) => StorageRepository.instance,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (ctx) => AuthBloc(
              authRepository: ctx.read<AuthRepository>(),
            )..add(const CheckAuthStatus()),
          ),
          BlocProvider<TasksBloc>(
            create: (ctx) => TasksBloc(
              tasksRepository: ctx.read<TasksRepository>(),
            )..add(const LoadTasks()),
          ),
          BlocProvider<CategoriesBloc>(
            create: (ctx) => CategoriesBloc(
              tasksRepository: ctx.read<TasksRepository>(),
            )..add(const LoadCategories()),
          ),
          BlocProvider<ProfileBloc>(
            create: (ctx) => ProfileBloc(
              authRepository: ctx.read<AuthRepository>(),
              preferencesRepository: ctx.read<PreferencesRepository>(),
              storageRepository: ctx.read<StorageRepository>(),
            )..add(const LoadProfileEvent()),
          ),
        ],
        child: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is Authenticated || state is Unauthenticated) {
              context.read<TasksRepository>().resetCache();
              context.read<TasksBloc>().add(const LoadTasks());
              context.read<CategoriesBloc>().add(const LoadCategories());
              context.read<ProfileBloc>().add(const LoadProfileEvent());
            }
          },
          child: MaterialApp.router(
            title: AppConfig.appTitle,
            debugShowCheckedModeBanner: AppConfig.isDev,
            theme: AppTheme.lightTheme,
            routerConfig: appRouter,
          ),
        ),
      ),
    );
  }
}
