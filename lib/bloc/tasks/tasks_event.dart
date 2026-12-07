import '../../core/data/mock_data.dart';

/// Події керування списком завдань (ЛР5 BLoC)
abstract class TasksEvent {
  const TasksEvent();
}

/// Завантаження завдань із репозиторію / локального сховища
class LoadTasks extends TasksEvent {
  const LoadTasks();
}

/// Додавання нового завдання
class AddTaskEvent extends TasksEvent {
  final TaskItem task;

  const AddTaskEvent(this.task);
}

/// Оновлення існуючого завдання
class UpdateTaskEvent extends TasksEvent {
  final TaskItem task;

  const UpdateTaskEvent(this.task);
}

/// Видалення завдання
class DeleteTaskEvent extends TasksEvent {
  final String taskId;

  const DeleteTaskEvent(this.taskId);
}

/// Переведення завдання у статус "В процесі" (ЛР2 FR-12: кнопка "Почати")
class StartTaskEvent extends TasksEvent {
  final String taskId;

  const StartTaskEvent(this.taskId);
}

/// Перемикання прапорця виконання завдання
class ToggleTaskStatusEvent extends TasksEvent {
  final String taskId;

  const ToggleTaskStatusEvent(this.taskId);
}

/// Фільтрація завдань за категорією або статусом
class FilterTasksEvent extends TasksEvent {
  final String? category;
  final String? statusFilter;
  final String? searchQuery;

  const FilterTasksEvent({
    this.category,
    this.statusFilter,
    this.searchQuery,
  });
}

/// Сортування завдань (за дедлайном, назвою, статусом)
class SortTasksEvent extends TasksEvent {
  final TaskSortOption sortOption;

  const SortTasksEvent(this.sortOption);
}
