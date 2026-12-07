import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/data/mock_data.dart';
import 'preferences_repository.dart';

/// Репозиторій для керування завданнями та категоріями з синхронізацією у Cloud Firestore
/// та локальним кешуванням у SharedPreferences (ЛР5 + ЛР6)
class TasksRepository {
  final PreferencesRepository _preferencesRepository;
  final FirebaseFirestore? _firestoreOverride;
  final FirebaseAuth? _authOverride;

  List<TaskItem>? _cachedTasks;
  List<CategoryItem>? _cachedCategories;

  TasksRepository({
    PreferencesRepository? preferencesRepository,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _preferencesRepository = preferencesRepository ?? PreferencesRepository.instance,
        _firestoreOverride = firestore,
        _authOverride = auth;

  static final TasksRepository instance = TasksRepository();

  FirebaseFirestore? get _firestore {
    if (_firestoreOverride != null) return _firestoreOverride;
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  String? get _uid {
    if (_authOverride != null) return _authOverride.currentUser?.uid;
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  CollectionReference<Map<String, dynamic>>? get _tasksCollection {
    final db = _firestore;
    final uid = _uid;
    if (db == null || uid == null) return null;
    return db.collection('users').doc(uid).collection('tasks');
  }

  CollectionReference<Map<String, dynamic>>? get _categoriesCollection {
    final db = _firestore;
    final uid = _uid;
    if (db == null || uid == null) return null;
    return db.collection('users').doc(uid).collection('categories');
  }

  /// Скидає кеш у пам'яті (наприклад, при зміні користувача)
  void resetCache() {
    _cachedTasks = null;
    _cachedCategories = null;
  }

  // ===================== Завдання (Tasks) =====================

  /// Отримання списку завдань (Cloud Firestore -> кеш SharedPreferences)
  Future<List<TaskItem>> getTasks() async {
    final col = _tasksCollection;
    if (col != null) {
      try {
        final snapshot = await col.orderBy('createdAt', descending: true).get();
        if (snapshot.docs.isNotEmpty) {
          _cachedTasks = snapshot.docs
              .map((doc) => TaskItem.fromFirestore(doc).withComputedStatus())
              .toList();
          await _preferencesRepository.saveTasks(_cachedTasks!);
          return List.unmodifiable(_cachedTasks!);
        } else {
          // Якщо у нового користувача в Firestore ще немає завдань — ініціалізуємо початковими прикладами
          final localTasks = await _preferencesRepository.loadTasks();
          final seedTasks = (localTasks != null && localTasks.isNotEmpty)
              ? localTasks
              : MockData.tasks;
          final batch = _firestore!.batch();
          for (final task in seedTasks) {
            batch.set(col.doc(task.id), task.toFirestore());
          }
          await batch.commit();
          _cachedTasks = seedTasks.map((t) => t.withComputedStatus()).toList();
          await _preferencesRepository.saveTasks(_cachedTasks!);
          return List.unmodifiable(_cachedTasks!);
        }
      } catch (_) {
        // Офлайн fallback нижче
      }
    }

    if (_cachedTasks != null) {
      return List.unmodifiable(_cachedTasks!.map((t) => t.withComputedStatus()));
    }

    final localTasks = await _preferencesRepository.loadTasks();
    if (localTasks != null && localTasks.isNotEmpty) {
      _cachedTasks = localTasks.map((t) => t.withComputedStatus()).toList();
    } else {
      _cachedTasks = MockData.tasks.map((t) => t.withComputedStatus()).toList();
      await _preferencesRepository.saveTasks(_cachedTasks!);
    }

    return List.unmodifiable(_cachedTasks!);
  }

  /// Додавання нового завдання (FR-8)
  Future<TaskItem> addTask(TaskItem task) async {
    final now = DateTime.now();
    final prepared = task.copyWith(
      createdAt: task.createdAt ?? now,
      updatedAt: now,
    ).withComputedStatus();

    final col = _tasksCollection;
    if (col != null) {
      try {
        await col.doc(prepared.id).set(prepared.toFirestore());
      } catch (_) {}
    }

    final tasks = List<TaskItem>.from(_cachedTasks ?? await getTasks());
    tasks.insert(0, prepared);
    _cachedTasks = tasks;
    await _preferencesRepository.saveTasks(tasks);
    MockData.addTask(prepared);
    return prepared;
  }

  /// Оновлення існуючого завдання (FR-10)
  Future<TaskItem> updateTask(TaskItem task) async {
    final updated = task.copyWith(updatedAt: DateTime.now()).withComputedStatus();

    final col = _tasksCollection;
    if (col != null) {
      try {
        await col.doc(updated.id).set(updated.toFirestore(), SetOptions(merge: true));
      } catch (_) {}
    }

    final tasks = List<TaskItem>.from(_cachedTasks ?? await getTasks());
    final index = tasks.indexWhere((t) => t.id == updated.id);
    if (index != -1) {
      tasks[index] = updated;
      _cachedTasks = tasks;
      await _preferencesRepository.saveTasks(tasks);
      MockData.updateTask(updated);
    }
    return updated;
  }

  /// Переведення завдання у статус "В процесі" (FR-12: кнопка "Почати")
  Future<TaskItem?> startTask(String taskId) async {
    final tasks = List<TaskItem>.from(_cachedTasks ?? await getTasks());
    final index = tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return null;

    final updated = tasks[index].copyWith(
      status: TaskStatus.inProgress,
      isCompleted: false,
      updatedAt: DateTime.now(),
    );

    return updateTask(updated);
  }

  /// Перемикання статусу виконання завдання (FR-12: кнопка "Виконано")
  Future<TaskItem?> toggleTaskCompletion(String taskId) async {
    final tasks = List<TaskItem>.from(_cachedTasks ?? await getTasks());
    final index = tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return null;

    final current = tasks[index];
    final bool newCompleted = !current.isCompleted;
    final updated = current.copyWith(
      isCompleted: newCompleted,
      status: newCompleted ? TaskStatus.completed : TaskStatus.new_,
      updatedAt: DateTime.now(),
    ).withComputedStatus();

    return updateTask(updated);
  }

  /// Видалення завдання за ідентифікатором (FR-11)
  Future<void> deleteTask(String taskId) async {
    final col = _tasksCollection;
    if (col != null) {
      try {
        await col.doc(taskId).delete();
      } catch (_) {}
    }

    final tasks = List<TaskItem>.from(_cachedTasks ?? await getTasks());
    tasks.removeWhere((t) => t.id == taskId);
    _cachedTasks = tasks;
    await _preferencesRepository.saveTasks(tasks);
    MockData.deleteTask(taskId);
  }

  // ===================== Категорії (Categories) =====================

  /// Отримання списку категорій (Cloud Firestore -> кеш SharedPreferences)
  Future<List<CategoryItem>> getCategories() async {
    final col = _categoriesCollection;
    if (col != null) {
      try {
        final snapshot = await col.get();
        if (snapshot.docs.isNotEmpty) {
          _cachedCategories = snapshot.docs.map(CategoryItem.fromFirestore).toList();
          await _preferencesRepository.saveCategories(_cachedCategories!);
          return List.unmodifiable(_cachedCategories!);
        } else {
          final localCategories = await _preferencesRepository.loadCategories();
          final seedCategories = (localCategories != null && localCategories.isNotEmpty)
              ? localCategories
              : MockData.categories;
          final batch = _firestore!.batch();
          for (final cat in seedCategories) {
            batch.set(col.doc(cat.id), cat.toFirestore());
          }
          await batch.commit();
          _cachedCategories = List.of(seedCategories);
          await _preferencesRepository.saveCategories(_cachedCategories!);
          return List.unmodifiable(_cachedCategories!);
        }
      } catch (_) {
        // Офлайн fallback
      }
    }

    if (_cachedCategories != null) {
      return List.unmodifiable(_cachedCategories!);
    }

    final localCategories = await _preferencesRepository.loadCategories();
    if (localCategories != null && localCategories.isNotEmpty) {
      _cachedCategories = List.of(localCategories);
    } else {
      _cachedCategories = List.of(MockData.categories);
      await _preferencesRepository.saveCategories(_cachedCategories!);
    }

    return List.unmodifiable(_cachedCategories!);
  }

  /// Додавання нової категорії з перевіркою унікальності назви (FR-13)
  Future<CategoryItem> addCategory(CategoryItem category) async {
    final trimmedName = category.name.trim();
    if (trimmedName.isEmpty) {
      throw Exception('Введіть назву категорії');
    }

    final categories = List<CategoryItem>.from(_cachedCategories ?? await getCategories());
    final duplicate = categories.any(
      (c) => c.name.toLowerCase() == trimmedName.toLowerCase(),
    );
    if (duplicate) {
      throw Exception('Категорія з такою назвою вже існує');
    }

    final prepared = category.copyWith(
      name: trimmedName,
      createdAt: category.createdAt ?? DateTime.now(),
    );

    final col = _categoriesCollection;
    if (col != null) {
      try {
        await col.doc(prepared.id).set(prepared.toFirestore());
      } catch (_) {}
    }

    categories.add(prepared);
    _cachedCategories = categories;
    await _preferencesRepository.saveCategories(categories);
    return prepared;
  }

  /// Перейменування / оновлення існуючої категорії (FR-13)
  Future<CategoryItem> updateCategory(CategoryItem category) async {
    final trimmedName = category.name.trim();
    if (trimmedName.isEmpty) {
      throw Exception('Введіть назву категорії');
    }

    final categories = List<CategoryItem>.from(_cachedCategories ?? await getCategories());
    final duplicate = categories.any(
      (c) => c.id != category.id && c.name.toLowerCase() == trimmedName.toLowerCase(),
    );
    if (duplicate) {
      throw Exception('Категорія з такою назвою вже існує');
    }

    final index = categories.indexWhere((c) => c.id == category.id);
    final oldName = index != -1 ? categories[index].name : null;
    final prepared = category.copyWith(name: trimmedName);

    final col = _categoriesCollection;
    if (col != null) {
      try {
        await col.doc(prepared.id).set(prepared.toFirestore(), SetOptions(merge: true));
      } catch (_) {}
    }

    if (index != -1) {
      categories[index] = prepared;
      _cachedCategories = categories;
      await _preferencesRepository.saveCategories(categories);
    }

    // Оновлюємо назву категорії у всіх пов'язаних завданнях
    if (oldName != null && oldName != trimmedName) {
      final tasks = List<TaskItem>.from(_cachedTasks ?? await getTasks());
      bool tasksChanged = false;
      for (int i = 0; i < tasks.length; i++) {
        if (tasks[i].category == oldName) {
          final updatedTask = tasks[i].copyWith(
            category: trimmedName,
            updatedAt: DateTime.now(),
          );
          tasks[i] = updatedTask;
          tasksChanged = true;
          final tasksCol = _tasksCollection;
          if (tasksCol != null) {
            try {
              await tasksCol.doc(updatedTask.id).update({'category': trimmedName});
            } catch (_) {}
          }
        }
      }
      if (tasksChanged) {
        _cachedTasks = tasks;
        await _preferencesRepository.saveTasks(tasks);
      }
    }

    return prepared;
  }

  /// Видалення категорії (FR-13: заборонено, якщо в категорії є завдання)
  Future<void> deleteCategory(String categoryId) async {
    final categories = List<CategoryItem>.from(_cachedCategories ?? await getCategories());
    final targetIndex = categories.indexWhere((c) => c.id == categoryId);
    if (targetIndex == -1) return;

    final targetCategory = categories[targetIndex];
    final tasks = await getTasks();
    final hasTasks = tasks.any((t) => t.category == targetCategory.name);
    if (hasTasks) {
      throw Exception('Спочатку перенесіть або видаліть завдання');
    }

    final col = _categoriesCollection;
    if (col != null) {
      try {
        await col.doc(categoryId).delete();
      } catch (_) {}
    }

    categories.removeAt(targetIndex);
    _cachedCategories = categories;
    await _preferencesRepository.saveCategories(categories);
  }
}
