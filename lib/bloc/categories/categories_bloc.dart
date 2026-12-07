import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/data/mock_data.dart';
import '../../repositories/tasks_repository.dart';
import 'categories_event.dart';
import 'categories_state.dart';

/// BLoC керування списком категорій та їх CRUD (ЛР5)
class CategoriesBloc extends Bloc<CategoriesEvent, CategoriesState> {
  final TasksRepository _tasksRepository;

  CategoriesBloc({TasksRepository? tasksRepository})
      : _tasksRepository = tasksRepository ?? TasksRepository.instance,
        super(const CategoriesInitial()) {
    on<LoadCategories>(_onLoadCategories);
    on<AddCategoryEvent>(_onAddCategory);
    on<UpdateCategoryEvent>(_onUpdateCategory);
    on<DeleteCategoryEvent>(_onDeleteCategory);
  }

  Future<void> _onLoadCategories(LoadCategories event, Emitter<CategoriesState> emit) async {
    emit(const CategoriesLoading());
    try {
      final categories = await _tasksRepository.getCategories();
      emit(CategoriesLoaded(categories));
    } catch (e) {
      emit(CategoriesError('Не вдалося завантажити категорії: ${e.toString()}'));
    }
  }

  String _formatError(Object e) {
    final raw = e.toString();
    return raw.startsWith('Exception: ') ? raw.substring('Exception: '.length) : raw;
  }

  List<CategoryItem> get _currentCategories {
    final s = state;
    if (s is CategoriesLoaded) return s.categories;
    if (s is CategoriesError) return s.categories;
    return const [];
  }

  Future<void> _onAddCategory(AddCategoryEvent event, Emitter<CategoriesState> emit) async {
    try {
      await _tasksRepository.addCategory(event.category);
      final categories = await _tasksRepository.getCategories();
      emit(CategoriesLoaded(categories));
    } catch (e) {
      emit(CategoriesError(_formatError(e), categories: _currentCategories));
    }
  }

  Future<void> _onUpdateCategory(UpdateCategoryEvent event, Emitter<CategoriesState> emit) async {
    try {
      await _tasksRepository.updateCategory(event.category);
      final categories = await _tasksRepository.getCategories();
      emit(CategoriesLoaded(categories));
    } catch (e) {
      emit(CategoriesError(_formatError(e), categories: _currentCategories));
    }
  }

  Future<void> _onDeleteCategory(DeleteCategoryEvent event, Emitter<CategoriesState> emit) async {
    try {
      await _tasksRepository.deleteCategory(event.categoryId);
      final categories = await _tasksRepository.getCategories();
      emit(CategoriesLoaded(categories));
    } catch (e) {
      emit(CategoriesError(_formatError(e), categories: _currentCategories));
    }
  }
}
