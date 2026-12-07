import '../../core/data/mock_data.dart';

/// Стани списку категорій (ЛР5 BLoC)
abstract class CategoriesState {
  const CategoriesState();
}

/// Початковий стан
class CategoriesInitial extends CategoriesState {
  const CategoriesInitial();
}

/// Стан завантаження категорій
class CategoriesLoading extends CategoriesState {
  const CategoriesLoading();
}

/// Категорії успішно завантажені
class CategoriesLoaded extends CategoriesState {
  final List<CategoryItem> categories;

  const CategoriesLoaded(this.categories);

  int get totalCategories => categories.length;
  int get totalTasksInCategories => categories.fold(0, (sum, c) => sum + c.taskCount);
}

/// Помилка під час операцій із категоріями
class CategoriesError extends CategoriesState {
  final String message;
  final List<CategoryItem> categories;

  const CategoriesError(this.message, {this.categories = const []});
}
