import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/categories/categories_bloc.dart';
import '../../bloc/categories/categories_event.dart';
import '../../bloc/categories/categories_state.dart';
import '../../bloc/tasks/tasks_bloc.dart';
import '../../bloc/tasks/tasks_event.dart';
import '../../bloc/tasks/tasks_state.dart';
import '../../core/data/mock_data.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/category_card.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/secondary_button.dart';

/// Екран категорій згідно з макетом "Категорії.png" із використанням BLoC (ЛР5)
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  void _showCategoryDialog(
    BuildContext context,
    List<CategoryItem> existingCategories, [
    CategoryItem? category,
  ]) {
    final bool isEditing = category != null;
    final controller = TextEditingController(text: isEditing ? category.name : '');

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        String? errorText;

        return StatefulBuilder(
          builder: (_, setDialogState) {
            return Dialog(
              backgroundColor: AppColors.surface,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: AppSpacing.borderRadiusXl,
              ),
              insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xxxl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEditing ? 'Редагувати категорію' : 'Нова категорія',
                        style: AppTypography.h2,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      const Text(
                        'Об\'єднайте схожі домашні справи в одну категорію.',
                        style: AppTypography.subtitle,
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      AppTextField(
                        label: 'Назва',
                        hintText: 'Наприклад, Балкон, Рослини',
                        controller: controller,
                        onChanged: (_) {
                          if (errorText != null) {
                            setDialogState(() => errorText = null);
                          }
                        },
                      ),
                      if (errorText != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          errorText!,
                          style: AppTypography.bodySmall.copyWith(color: AppColors.danger),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.xxxl),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          SecondaryButton(
                            label: 'Скасувати',
                            textColor: AppColors.primary,
                            onPressed: () => Navigator.of(dialogContext).pop(),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          PrimaryButton(
                            label: 'Зберегти',
                            isFullWidth: false,
                            onPressed: () {
                              final name = controller.text.trim();
                              if (name.isEmpty) {
                                setDialogState(() => errorText = 'Введіть назву категорії');
                                return;
                              }

                              final isDuplicate = existingCategories.any(
                                (c) =>
                                    (!isEditing || c.id != category.id) &&
                                    c.name.toLowerCase() == name.toLowerCase(),
                              );
                              if (isDuplicate) {
                                setDialogState(
                                  () => errorText = 'Категорія з такою назвою вже існує',
                                );
                                return;
                              }

                              if (isEditing) {
                                final updated = category.copyWith(name: name);
                                context.read<CategoriesBloc>().add(UpdateCategoryEvent(updated));
                                context.read<TasksBloc>().add(const LoadTasks());
                              } else {
                                final newCategory = CategoryItem(
                                  id: 'cat-${DateTime.now().millisecondsSinceEpoch}',
                                  name: name,
                                  taskCount: 0,
                                  completedCount: 0,
                                  icon: Icons.folder_outlined,
                                  createdAt: DateTime.now(),
                                );
                                context.read<CategoriesBloc>().add(AddCategoryEvent(newCategory));
                              }

                              Navigator.of(dialogContext).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isEditing ? 'Категорію оновлено' : 'Категорію створено',
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDeleteCategory(BuildContext context, CategoryItem category, int liveTaskCount) {
    ConfirmDialog.show(
      context,
      title: 'Видалити категорію?',
      message: 'Ви впевнені, що хочете видалити категорію «${category.name}»?',
      confirmLabel: 'Видалити',
      onConfirm: () {
        if (liveTaskCount > 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Спочатку перенесіть або видаліть завдання'),
              backgroundColor: AppColors.danger,
            ),
          );
          return;
        }
        context.read<CategoriesBloc>().add(DeleteCategoryEvent(category.id));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Категорію «${category.name}» видалено')),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CategoriesBloc, CategoriesState>(
      listener: (context, state) {
        if (state is CategoriesError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.danger,
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is CategoriesLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final rawCategories = state is CategoriesLoaded
            ? state.categories
            : (state is CategoriesError && state.categories.isNotEmpty
                ? state.categories
                : MockData.categories);

        // Підраховуємо актуальну кількість завдань у кожній категорії з TasksBloc
        final tasksState = context.watch<TasksBloc>().state;
        final List<CategoryItem> categories = rawCategories.map((cat) {
          if (tasksState is TasksLoaded) {
            final matching = tasksState.allTasks.where((t) => t.category == cat.name).toList();
            final done = matching
                .where((t) => t.status == TaskStatus.completed || t.isCompleted)
                .length;
            return cat.copyWith(taskCount: matching.length, completedCount: done);
          }
          return cat;
        }).toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxxl,
            vertical: AppSpacing.xxl,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Верхній заголовок з кнопкою додавання
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final bool isNarrow = constraints.maxWidth < 600;

                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Категорії',
                                style: AppTypography.h1,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                '${categories.length} категорії',
                                style: AppTypography.subtitle,
                              ),
                            ],
                          ),
                          if (!isNarrow)
                            PrimaryButton(
                              label: 'Додати категорію',
                              icon: const Icon(Icons.add, size: 18, color: Colors.white),
                              isFullWidth: false,
                              onPressed: () => _showCategoryDialog(context, categories),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Список карток категорій
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: categories.length,
                    separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      return CategoryCard(
                        category: category,
                        onEdit: () => _showCategoryDialog(context, categories, category),
                        onDelete: () => _confirmDeleteCategory(
                          context,
                          category,
                          category.taskCount,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Підказка внизу сторінки
                  Text(
                    'Редагуйте назви категорій або додавайте нові для своїх справ.',
                    style: AppTypography.subtitle.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
