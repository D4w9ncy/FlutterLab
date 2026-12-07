import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/data/mock_data.dart';
import '../../repositories/tasks_repository.dart';
import 'tasks_event.dart';
import 'tasks_state.dart';

/// BLoC керування завданнями, їх фільтрацією, сортуванням та CRUD-операціями (ЛР5)
class TasksBloc extends Bloc<TasksEvent, TasksState> {
  final TasksRepository _tasksRepository;

  TasksBloc({TasksRepository? tasksRepository})
      : _tasksRepository = tasksRepository ?? TasksRepository.instance,
        super(const TasksInitial()) {
    on<LoadTasks>(_onLoadTasks);
    on<AddTaskEvent>(_onAddTask);
    on<UpdateTaskEvent>(_onUpdateTask);
    on<DeleteTaskEvent>(_onDeleteTask);
    on<StartTaskEvent>(_onStartTask);
    on<ToggleTaskStatusEvent>(_onToggleTaskStatus);
    on<FilterTasksEvent>(_onFilterTasks);
    on<SortTasksEvent>(_onSortTasks);
  }

  List<TaskItem> _applyFilterAndSort({
    required List<TaskItem> all,
    required String category,
    required String statusFilter,
    required TaskSortOption sortOption,
    required String searchQuery,
  }) {
    var result = all.map((t) => t.withComputedStatus()).where((task) {
      if (category != 'Усі категорії' && task.category != category) {
        return false;
      }
      if (statusFilter != 'Усі' && task.status.label != statusFilter) {
        return false;
      }
      if (searchQuery.trim().isNotEmpty &&
          !task.title.toLowerCase().contains(searchQuery.toLowerCase().trim())) {
        return false;
      }
      return true;
    }).toList();

    switch (sortOption) {
      case TaskSortOption.title:
        result.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
        break;
      case TaskSortOption.status:
        result.sort((a, b) => a.status.index.compareTo(b.status.index));
        break;
      case TaskSortOption.deadline:
        result.sort((a, b) {
          final da = a.effectiveDueAt;
          final db = b.effectiveDueAt;
          if (da == null && db == null) return 0;
          if (da == null) return 1;
          if (db == null) return -1;
          return da.compareTo(db);
        });
        break;
    }

    return result;
  }

  Future<void> _onLoadTasks(LoadTasks event, Emitter<TasksState> emit) async {
    emit(const TasksLoading());
    try {
      final allTasks = await _tasksRepository.getTasks();
      final filtered = _applyFilterAndSort(
        all: allTasks,
        category: 'Усі категорії',
        statusFilter: 'Усі',
        sortOption: TaskSortOption.deadline,
        searchQuery: '',
      );
      emit(TasksLoaded(
        allTasks: allTasks,
        filteredTasks: filtered,
      ));
    } catch (e) {
      emit(TasksError('Не вдалося завантажити завдання: ${e.toString()}'));
    }
  }

  Future<void> _onAddTask(AddTaskEvent event, Emitter<TasksState> emit) async {
    try {
      await _tasksRepository.addTask(event.task);
      final allTasks = await _tasksRepository.getTasks();

      final current = state is TasksLoaded
          ? (state as TasksLoaded)
          : const TasksLoaded(allTasks: [], filteredTasks: []);

      final filtered = _applyFilterAndSort(
        all: allTasks,
        category: current.selectedCategory,
        statusFilter: current.selectedStatusFilter,
        sortOption: current.sortOption,
        searchQuery: current.searchQuery,
      );

      emit(current.copyWith(
        allTasks: allTasks,
        filteredTasks: filtered,
      ));
    } catch (e) {
      emit(TasksError('Не вдалося додати завдання: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateTask(UpdateTaskEvent event, Emitter<TasksState> emit) async {
    try {
      await _tasksRepository.updateTask(event.task);
      final allTasks = await _tasksRepository.getTasks();

      final current = state is TasksLoaded
          ? (state as TasksLoaded)
          : const TasksLoaded(allTasks: [], filteredTasks: []);

      final filtered = _applyFilterAndSort(
        all: allTasks,
        category: current.selectedCategory,
        statusFilter: current.selectedStatusFilter,
        sortOption: current.sortOption,
        searchQuery: current.searchQuery,
      );

      emit(current.copyWith(
        allTasks: allTasks,
        filteredTasks: filtered,
      ));
    } catch (e) {
      emit(TasksError('Не вдалося оновити завдання: ${e.toString()}'));
    }
  }

  Future<void> _onDeleteTask(DeleteTaskEvent event, Emitter<TasksState> emit) async {
    try {
      await _tasksRepository.deleteTask(event.taskId);
      final allTasks = await _tasksRepository.getTasks();

      final current = state is TasksLoaded
          ? (state as TasksLoaded)
          : const TasksLoaded(allTasks: [], filteredTasks: []);

      final filtered = _applyFilterAndSort(
        all: allTasks,
        category: current.selectedCategory,
        statusFilter: current.selectedStatusFilter,
        sortOption: current.sortOption,
        searchQuery: current.searchQuery,
      );

      emit(current.copyWith(
        allTasks: allTasks,
        filteredTasks: filtered,
      ));
    } catch (e) {
      emit(TasksError('Не вдалося видалити завдання: ${e.toString()}'));
    }
  }

  Future<void> _onStartTask(StartTaskEvent event, Emitter<TasksState> emit) async {
    try {
      await _tasksRepository.startTask(event.taskId);
      final allTasks = await _tasksRepository.getTasks();

      final current = state is TasksLoaded
          ? (state as TasksLoaded)
          : const TasksLoaded(allTasks: [], filteredTasks: []);

      final filtered = _applyFilterAndSort(
        all: allTasks,
        category: current.selectedCategory,
        statusFilter: current.selectedStatusFilter,
        sortOption: current.sortOption,
        searchQuery: current.searchQuery,
      );

      emit(current.copyWith(
        allTasks: allTasks,
        filteredTasks: filtered,
      ));
    } catch (e) {
      emit(TasksError('Не вдалося змінити статус: ${e.toString()}'));
    }
  }

  Future<void> _onToggleTaskStatus(ToggleTaskStatusEvent event, Emitter<TasksState> emit) async {
    try {
      await _tasksRepository.toggleTaskCompletion(event.taskId);
      final allTasks = await _tasksRepository.getTasks();

      final current = state is TasksLoaded
          ? (state as TasksLoaded)
          : const TasksLoaded(allTasks: [], filteredTasks: []);

      final filtered = _applyFilterAndSort(
        all: allTasks,
        category: current.selectedCategory,
        statusFilter: current.selectedStatusFilter,
        sortOption: current.sortOption,
        searchQuery: current.searchQuery,
      );

      emit(current.copyWith(
        allTasks: allTasks,
        filteredTasks: filtered,
      ));
    } catch (e) {
      emit(TasksError('Не вдалося змінити статус: ${e.toString()}'));
    }
  }

  void _onFilterTasks(FilterTasksEvent event, Emitter<TasksState> emit) {
    if (state is TasksLoaded) {
      final current = state as TasksLoaded;
      final category = event.category ?? current.selectedCategory;
      final statusFilter = event.statusFilter ?? current.selectedStatusFilter;
      final searchQuery = event.searchQuery ?? current.searchQuery;

      final filtered = _applyFilterAndSort(
        all: current.allTasks,
        category: category,
        statusFilter: statusFilter,
        sortOption: current.sortOption,
        searchQuery: searchQuery,
      );

      emit(current.copyWith(
        filteredTasks: filtered,
        selectedCategory: category,
        selectedStatusFilter: statusFilter,
        searchQuery: searchQuery,
      ));
    }
  }

  void _onSortTasks(SortTasksEvent event, Emitter<TasksState> emit) {
    if (state is TasksLoaded) {
      final current = state as TasksLoaded;

      final filtered = _applyFilterAndSort(
        all: current.allTasks,
        category: current.selectedCategory,
        statusFilter: current.selectedStatusFilter,
        sortOption: event.sortOption,
        searchQuery: current.searchQuery,
      );

      emit(current.copyWith(
        filteredTasks: filtered,
        sortOption: event.sortOption,
      ));
    }
  }
}
