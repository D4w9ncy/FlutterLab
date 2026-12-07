import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/categories/categories_bloc.dart';
import '../../bloc/categories/categories_state.dart';
import '../../bloc/tasks/tasks_bloc.dart';
import '../../bloc/tasks/tasks_event.dart';
import '../../bloc/tasks/tasks_state.dart';
import '../../core/data/mock_data.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/priority_chip.dart';
import '../../core/widgets/task_card.dart';

/// Екран списку всіх завдань згідно з макетом "Список завдань.png" із використанням BLoC (ЛР5)
class TasksListScreen extends StatefulWidget {
  const TasksListScreen({super.key});

  @override
  State<TasksListScreen> createState() => _TasksListScreenState();
}

class _TasksListScreenState extends State<TasksListScreen> {
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey = GlobalKey<RefreshIndicatorState>();

  final List<String> _statusFilters = [
    'Усі',
    'Нове',
    'В процесі',
    'Виконано',
    'Прострочено',
  ];

  Future<void> _onRefresh() async {
    context.read<TasksBloc>().add(const LoadTasks());
    await Future.delayed(const Duration(milliseconds: 400));
    if (mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Список завдань оновлено'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  void _onToggleComplete(TaskItem task) {
    context.read<TasksBloc>().add(ToggleTaskStatusEvent(task.id));
  }

  void _onDeleteTask(TaskItem task) {
    ConfirmDialog.show(
      context,
      onConfirm: () {
        context.read<TasksBloc>().add(DeleteTaskEvent(task.id));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Завдання видалено'),
            duration: Duration(seconds: 1),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TasksBloc, TasksState>(
      builder: (context, state) {
        if (state is TasksLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final tasksState = state is TasksLoaded
            ? state
            : const TasksLoaded(allTasks: [], filteredTasks: []);

        final filteredTasks = tasksState.filteredTasks;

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
                  // Заголовок сторінки з кнопками дій
                  _buildHeader(context, filteredTasks.length, tasksState.sortOption),
                  const SizedBox(height: AppSpacing.xxl),

                  // Панель фільтрів (Категорії + Статуси + Сортування)
                  _buildFiltersBar(context, tasksState),
                  const SizedBox(height: AppSpacing.xxl),

                  // Список завдань із підтримкою RefreshIndicator
                  ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context).copyWith(
                      dragDevices: {
                        PointerDeviceKind.touch,
                        PointerDeviceKind.mouse,
                        PointerDeviceKind.trackpad,
                      },
                    ),
                    child: RefreshIndicator(
                      key: _refreshIndicatorKey,
                      color: AppColors.primary,
                      backgroundColor: AppColors.surface,
                      onRefresh: _onRefresh,
                      child: filteredTasks.isEmpty
                          ? ListView(
                              shrinkWrap: true,
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: const [
                                Padding(
                                  padding: EdgeInsets.all(AppSpacing.huge),
                                  child: Center(
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.inbox_outlined,
                                          size: 48,
                                          color: AppColors.textMuted,
                                        ),
                                        SizedBox(height: AppSpacing.md),
                                        Text(
                                          'Немає завдань за обраними фільтрами',
                                          style: AppTypography.subtitle,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              physics: const AlwaysScrollableScrollPhysics(),
                              itemCount: filteredTasks.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: AppSpacing.md),
                              itemBuilder: (context, index) {
                                final task = filteredTasks[index];
                                return TaskCard(
                                  task: task,
                                  showDate: true,
                                  onTap: () => context.go('/tasks/${task.id}'),
                                  onEdit: () => context.go('/tasks/${task.id}/edit'),
                                  onToggleComplete: () => _onToggleComplete(task),
                                  onDelete: () => _onDeleteTask(task),
                                );
                              },
                            ),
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

  Widget _buildHeader(BuildContext context, int taskCount, TaskSortOption currentSort) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isNarrow = constraints.maxWidth < 650;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Завдання',
                  style: AppTypography.h1,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '$taskCount завдань · ${currentSort.label}',
                  style: AppTypography.subtitle,
                ),
              ],
            ),
            Row(
              children: [
                // Випадаюче меню сортування
                PopupMenuButton<TaskSortOption>(
                  tooltip: 'Сортування',
                  icon: const Icon(Icons.sort, color: AppColors.primary),
                  onSelected: (sortOption) {
                    context.read<TasksBloc>().add(SortTasksEvent(sortOption));
                  },
                  itemBuilder: (context) => TaskSortOption.values.map((opt) {
                    return PopupMenuItem<TaskSortOption>(
                      value: opt,
                      child: Row(
                        children: [
                          Icon(
                            opt == currentSort ? Icons.check : Icons.circle_outlined,
                            size: 16,
                            color: opt == currentSort ? AppColors.primary : AppColors.textMuted,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(opt.label),
                        ],
                      ),
                    );
                  }).toList(),
                ),

                // Кнопка для ручного запуску RefreshIndicator
                IconButton(
                  icon: const Icon(Icons.refresh, size: 22, color: AppColors.primary),
                  tooltip: 'Оновити список (RefreshIndicator)',
                  onPressed: () {
                    _refreshIndicatorKey.currentState?.show();
                  },
                ),
                if (!isNarrow) ...[
                  const SizedBox(width: AppSpacing.sm),
                  PrimaryButton(
                    label: 'Додати завдання',
                    icon: const Icon(Icons.add, size: 18, color: Colors.white),
                    isFullWidth: false,
                    onPressed: () => context.go('/tasks/new'),
                  ),
                ],
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildFiltersBar(BuildContext context, TasksLoaded tasksState) {
    return BlocBuilder<CategoriesBloc, CategoriesState>(
      builder: (context, catState) {
        final List<String> availableCategories = ['Усі категорії'];
        if (catState is CategoriesLoaded) {
          availableCategories.addAll(catState.categories.map((c) => c.name));
        } else {
          availableCategories.addAll([
            'Прибирання',
            'Кухня',
            'Покупки',
            'Ремонт',
            'Домашні справи',
          ]);
        }

        final selectedCat = availableCategories.contains(tasksState.selectedCategory)
            ? tasksState.selectedCategory
            : 'Усі категорії';

        return LayoutBuilder(
          builder: (context, constraints) {
            final bool isWrap = constraints.maxWidth < 750;

            final dropdown = Container(
              width: isWrap ? double.infinity : 200,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppSpacing.borderRadiusMd,
                border: Border.all(color: AppColors.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedCat,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.textSecondary),
                  style: AppTypography.body,
                  onChanged: (value) {
                    if (value != null) {
                      context.read<TasksBloc>().add(
                            FilterTasksEvent(category: value),
                          );
                    }
                  },
                  items: availableCategories.map((cat) {
                    return DropdownMenuItem<String>(
                      value: cat,
                      child: Text(cat),
                    );
                  }).toList(),
                ),
              ),
            );

            final chips = Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: _statusFilters.map((filter) {
                return StatusFilterChip(
                  label: filter,
                  isSelected: tasksState.selectedStatusFilter == filter,
                  onTap: () {
                    context.read<TasksBloc>().add(
                          FilterTasksEvent(statusFilter: filter),
                        );
                  },
                );
              }).toList(),
            );

            if (isWrap) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  dropdown,
                  const SizedBox(height: AppSpacing.md),
                  chips,
                ],
              );
            }

            return Row(
              children: [
                dropdown,
                const SizedBox(width: AppSpacing.lg),
                Expanded(child: chips),
              ],
            );
          },
        );
      },
    );
  }
}
