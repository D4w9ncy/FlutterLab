import '../../core/data/mock_data.dart';

/// Події керування категоріями (ЛР5 BLoC)
abstract class CategoriesEvent {
  const CategoriesEvent();
}

/// Завантаження категорій
class LoadCategories extends CategoriesEvent {
  const LoadCategories();
}

/// Додавання нової категорії
class AddCategoryEvent extends CategoriesEvent {
  final CategoryItem category;

  const AddCategoryEvent(this.category);
}

/// Оновлення існуючої категорії
class UpdateCategoryEvent extends CategoriesEvent {
  final CategoryItem category;

  const UpdateCategoryEvent(this.category);
}

/// Видалення категорії
class DeleteCategoryEvent extends CategoriesEvent {
  final String categoryId;

  const DeleteCategoryEvent(this.categoryId);
}
