import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutterlab/core/data/mock_data.dart';
import 'package:flutterlab/repositories/preferences_repository.dart';
import 'package:flutterlab/repositories/storage_repository.dart';
import 'package:flutterlab/repositories/tasks_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Lab 6 & Lab 2 Functional Requirements Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('FR-12: TaskItem.computedStatus marks past-due non-completed tasks as overdue', () {
      final pastTask = TaskItem(
        id: 'past-1',
        title: 'Минуле завдання',
        category: 'Кухня',
        dueDate: '1 січня 2020',
        dueTime: '10:00',
        status: TaskStatus.new_,
        dueAt: DateTime(2020, 1, 1, 10, 0),
      );
      expect(pastTask.computedStatus, TaskStatus.overdue);

      final completedPastTask = pastTask.copyWith(
        isCompleted: true,
        status: TaskStatus.completed,
      );
      expect(completedPastTask.computedStatus, TaskStatus.completed);
    });

    test('FR-13: TasksRepository forbids deleting category with tasks and duplicate names', () async {
      final repo = TasksRepository(preferencesRepository: PreferencesRepository());
      await repo.getTasks();
      await repo.getCategories();

      // Спроба видалити категорію "Кухня", у якій є завдання
      expect(
        () => repo.deleteCategory('cat-kitchen'),
        throwsA(isA<Exception>()),
      );

      // Спроба додати дублікат категорії
      expect(
        () => repo.addCategory(
          const CategoryItem(
            id: 'dup-1',
            name: 'кухня',
            taskCount: 0,
            icon: Icons.folder_outlined,
          ),
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('FR-6: StorageRepository validates format (JPG/PNG) and max size (2 MB)', () async {
      final storageRepo = StorageRepository();

      // Невірний формат
      expect(
        () => storageRepo.uploadAvatar(
          bytes: Uint8List.fromList([1, 2, 3]),
          fileName: 'avatar.gif',
          userId: 'user-1',
        ),
        throwsA(isA<StorageValidationException>()),
      );

      // Перевищення 2 МБ
      final oversized = Uint8List(StorageRepository.maxAvatarSizeBytes + 1);
      expect(
        () => storageRepo.uploadAvatar(
          bytes: oversized,
          fileName: 'avatar.png',
          userId: 'user-1',
        ),
        throwsA(isA<StorageValidationException>()),
      );
    });
  });
}
