import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutterlab/core/data/mock_data.dart';
import 'package:flutterlab/repositories/preferences_repository.dart';
import 'package:flutterlab/repositories/tasks_repository.dart';
import 'package:flutterlab/bloc/tasks/tasks_bloc.dart';
import 'package:flutterlab/bloc/tasks/tasks_event.dart';
import 'package:flutterlab/bloc/tasks/tasks_state.dart';
import 'package:flutterlab/bloc/categories/categories_bloc.dart';
import 'package:flutterlab/bloc/categories/categories_event.dart';
import 'package:flutterlab/bloc/categories/categories_state.dart';
import 'package:flutterlab/bloc/profile/profile_bloc.dart';
import 'package:flutterlab/bloc/profile/profile_event.dart';
import 'package:flutterlab/bloc/profile/profile_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Lab 5: SharedPreferences and PreferencesRepository Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('PreferencesRepository saves and loads tasks correctly', () async {
      final prefsRepo = PreferencesRepository();
      final testTasks = [
        const TaskItem(
          id: 'test-1',
          title: 'Тестове завдання',
          description: 'Опис тесту',
          category: 'Навчання',
          dueDate: '10 жовтня',
          dueTime: '18:00',
          status: TaskStatus.inProgress,
        ),
      ];

      await prefsRepo.saveTasks(testTasks);
      final loaded = await prefsRepo.loadTasks();

      expect(loaded, isNotNull);
      expect(loaded!.length, 1);
      expect(loaded.first.id, 'test-1');
      expect(loaded.first.title, 'Тестове завдання');
      expect(loaded.first.status, TaskStatus.inProgress);
    });

    test('PreferencesRepository saves and loads settings', () async {
      final prefsRepo = PreferencesRepository();

      await prefsRepo.setNotificationsEnabled(false);
      await prefsRepo.setDarkModeEnabled(true);
      await prefsRepo.setSortOption(TaskSortOption.deadline.name);

      expect(await prefsRepo.getNotificationsEnabled(), isFalse);
      expect(await prefsRepo.getDarkModeEnabled(), isTrue);
      expect(await prefsRepo.getSortOption(), TaskSortOption.deadline.name);
    });
  });

  group('Lab 5: TasksBloc Tests', () {
    late TasksRepository tasksRepo;
    late PreferencesRepository prefsRepo;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      prefsRepo = PreferencesRepository();
      tasksRepo = TasksRepository(preferencesRepository: prefsRepo);
    });

    test('LoadTasks loads initial mock tasks into TasksLoaded', () async {
      final bloc = TasksBloc(tasksRepository: tasksRepo);
      bloc.add(const LoadTasks());

      await expectLater(
        bloc.stream,
        emitsThrough(isA<TasksLoaded>().having(
          (s) => s.filteredTasks.isNotEmpty,
          'filteredTasks is not empty',
          true,
        )),
      );

      await bloc.close();
    });

    test('AddTaskEvent adds a new task', () async {
      final bloc = TasksBloc(tasksRepository: tasksRepo);
      bloc.add(const LoadTasks());

      await bloc.stream.firstWhere((state) => state is TasksLoaded);

      const newTask = TaskItem(
        id: 'new-task-1',
        title: 'Створити звіт',
        description: 'Опис звіту',
        category: 'Робота',
        dueDate: '15 жовтня',
        dueTime: '12:00',
        status: TaskStatus.new_,
      );

      bloc.add(const AddTaskEvent(newTask));

      await expectLater(
        bloc.stream,
        emits(isA<TasksLoaded>().having(
          (s) => s.allTasks.any((t) => t.id == 'new-task-1'),
          'contains new task',
          true,
        )),
      );

      await bloc.close();
    });

    test('ToggleTaskStatusEvent toggles task status', () async {
      final bloc = TasksBloc(tasksRepository: tasksRepo);
      bloc.add(const LoadTasks());

      final loadedState = await bloc.stream.firstWhere((s) => s is TasksLoaded) as TasksLoaded;
      final targetTask = loadedState.filteredTasks.first;
      final initialStatus = targetTask.status;

      bloc.add(ToggleTaskStatusEvent(targetTask.id));

      await expectLater(
        bloc.stream,
        emits(isA<TasksLoaded>().having(
          (s) => s.allTasks.firstWhere((t) => t.id == targetTask.id).status,
          'status toggled',
          initialStatus == TaskStatus.completed ? TaskStatus.inProgress : TaskStatus.completed,
        )),
      );

      await bloc.close();
    });

    test('FilterTasksEvent filters tasks by category', () async {
      final bloc = TasksBloc(tasksRepository: tasksRepo);
      bloc.add(const LoadTasks());

      await bloc.stream.firstWhere((s) => s is TasksLoaded);

      bloc.add(const FilterTasksEvent(category: 'Робота'));

      await expectLater(
        bloc.stream,
        emits(isA<TasksLoaded>().having(
          (s) => s.selectedCategory,
          'selectedCategory',
          'Робота',
        )),
      );

      await bloc.close();
    });
  });

  group('Lab 5: CategoriesBloc Tests', () {
    late TasksRepository tasksRepo;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      tasksRepo = TasksRepository(preferencesRepository: PreferencesRepository());
    });

    test('LoadCategories loads mock categories', () async {
      final bloc = CategoriesBloc(tasksRepository: tasksRepo);
      bloc.add(const LoadCategories());

      await expectLater(
        bloc.stream,
        emitsThrough(isA<CategoriesLoaded>().having(
          (s) => s.categories.isNotEmpty,
          'categories not empty',
          true,
        )),
      );

      await bloc.close();
    });
  });

  group('Lab 5: ProfileBloc Settings Tests', () {
    late PreferencesRepository prefsRepo;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      prefsRepo = PreferencesRepository();
    });

    test('ToggleNotificationsEvent updates notifications in state and storage', () async {
      final bloc = ProfileBloc(preferencesRepository: prefsRepo);

      bloc.add(const ToggleNotificationsEvent(false));

      await expectLater(
        bloc.stream,
        emitsThrough(isA<ProfileState>().having(
          (s) => s.notificationsEnabled,
          'notificationsEnabled',
          false,
        )),
      );

      expect(await prefsRepo.getNotificationsEnabled(), isFalse);
      await bloc.close();
    });
  });
}
