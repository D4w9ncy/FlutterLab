import '../../core/data/mock_data.dart';

/// Стани списку завдань (ЛР5 BLoC)
abstract class TasksState {
  const TasksState();
}

/// Початковий стан
class TasksInitial extends TasksState {
  const TasksInitial();
}

/// Стан завантаження списку
class TasksLoading extends TasksState {
  const TasksLoading();
}

/// Стан успішно завантажених завдань
class TasksLoaded extends TasksState {
  final List<TaskItem> allTasks;
  final List<TaskItem> filteredTasks;
  final String selectedCategory;
  final String selectedStatusFilter;
  final TaskSortOption sortOption;
  final String searchQuery;

  const TasksLoaded({
    required this.allTasks,
    required this.filteredTasks,
    this.selectedCategory = 'Усі категорії',
    this.selectedStatusFilter = 'Усі',
    this.sortOption = TaskSortOption.deadline,
    this.searchQuery = '',
  });

  // Статистичні показники для головного екрана
  int get statTotal => allTasks.length;
  int get statNew => allTasks.where((t) => t.status == TaskStatus.new_).length;
  int get statInProgress => allTasks.where((t) => t.status == TaskStatus.inProgress).length;
  int get statCompleted => allTasks.where((t) => t.status == TaskStatus.completed || t.isCompleted).length;
  int get statOverdue => allTasks.where((t) => t.status == TaskStatus.overdue).length;

  // Завдання на сьогодні для Dashboard
  List<TaskItem> get todayTasks {
    final today = allTasks.where((t) => t.dueDate.contains('10 жовтня')).toList();
    if (today.isNotEmpty) return today;
    return allTasks.take(4).toList();
  }

  // Одне прострочене завдання для блоку праворуч
  TaskItem? get overdueTask {
    try {
      return allTasks.firstWhere((t) => t.status == TaskStatus.overdue);
    } catch (_) {
      return allTasks.isNotEmpty ? allTasks.first : null;
    }
  }

  TasksLoaded copyWith({
    List<TaskItem>? allTasks,
    List<TaskItem>? filteredTasks,
    String? selectedCategory,
    String? selectedStatusFilter,
    TaskSortOption? sortOption,
    String? searchQuery,
  }) {
    return TasksLoaded(
      allTasks: allTasks ?? this.allTasks,
      filteredTasks: filteredTasks ?? this.filteredTasks,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedStatusFilter: selectedStatusFilter ?? this.selectedStatusFilter,
      sortOption: sortOption ?? this.sortOption,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

/// Стан помилки під час роботи із завданнями
class TasksError extends TasksState {
  final String message;

  const TasksError(this.message);
}
