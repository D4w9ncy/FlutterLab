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
import '../../core/widgets/category_card.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/priority_chip.dart';
import '../../core/widgets/secondary_button.dart';
import '../../core/widgets/stat_card.dart';
import '../../core/widgets/task_card.dart';

/// Головний екран (Dashboard) згідно з макетом "Головна.png" із використанням BLoC (ЛР5)
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey = GlobalKey<RefreshIndicatorState>();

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

  void _onToggleTaskComplete(TaskItem task) {
    context.read<TasksBloc>().add(ToggleTaskStatusEvent(task.id));
  }

  void _onDeleteTask(TaskItem task) {
    ConfirmDialog.show(
      context,
      onConfirm: () {
        context.read<TasksBloc>().add(DeleteTaskEvent(task.id));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TasksBloc, TasksState>(
      builder: (context, tasksState) {
        final state = tasksState is TasksLoaded
            ? tasksState
            : const TasksLoaded(allTasks: [], filteredTasks: []);

        return LayoutBuilder(
          builder: (context, constraints) {
            final bool isDesktop = constraints.maxWidth >= 960;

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
                      // Верхній рядок: Вітання та кнопка "+ Додати завдання"
                      _buildGreetingHeader(context),
                      const SizedBox(height: AppSpacing.xxl),

                      // Рядок із 4 карток статистики (з динамічними показниками з TasksBloc)
                      _buildStatsRow(isDesktop, state),
                      const SizedBox(height: AppSpacing.xxl),

                      // Двоколонковий вміст (Завдання на сьогодні зліва + Прострочені та Категорії справа)
                      if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Ліва колонка (Завдання на сьогодні з RefreshIndicator)
                            Expanded(
                              flex: 62,
                              child: _buildTodayTasksCard(context, state),
                            ),
                            const SizedBox(width: AppSpacing.xxl),

                            // Права колонка (Прострочені та Категорії)
                            Expanded(
                              flex: 38,
                              child: Column(
                                children: [
                                  _buildOverdueCard(context, state),
                                  const SizedBox(height: AppSpacing.xxl),
                                  _buildCategoriesSummaryCard(context),
                                ],
                              ),
                            ),
                          ],
                        )
                      else ...[
                        // Мобільне / планшетне розташування (одна колонка)
                        _buildTodayTasksCard(context, state),
                        const SizedBox(height: AppSpacing.xxl),
                        _buildOverdueCard(context, state),
                        const SizedBox(height: AppSpacing.xxl),
                        _buildCategoriesSummaryCard(context),
                      ],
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

  Widget _buildGreetingHeader(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isNarrow = constraints.maxWidth < 600;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Доброго дня!',
                    style: AppTypography.h1,
                  ),
                  SizedBox(height: AppSpacing.xs),
                  Text(
                    'Субота, 10 жовтня · Трохи порядку — більше спокою.',
                    style: AppTypography.subtitle,
                  ),
                ],
              ),
            ),
            if (!isNarrow) ...[
              const SizedBox(width: AppSpacing.lg),
              PrimaryButton(
                label: 'Додати завдання',
                icon: const Icon(Icons.add, size: 18, color: Colors.white),
                isFullWidth: false,
                onPressed: () => context.go('/tasks/new'),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildStatsRow(bool isDesktop, TasksLoaded state) {
    final cards = [
      StatCard(
        title: 'Нове',
        count: state.statNew,
        icon: Icons.add_box_outlined,
        iconColor: AppColors.neutral,
        iconBackgroundColor: AppColors.neutralContainer,
      ),
      StatCard(
        title: 'В процесі',
        count: state.statInProgress,
        icon: Icons.access_time,
        iconColor: AppColors.warning,
        iconBackgroundColor: AppColors.warningContainer,
      ),
      StatCard(
        title: 'Виконано',
        count: state.statCompleted,
        icon: Icons.check,
        iconColor: AppColors.success,
        iconBackgroundColor: AppColors.successContainer,
      ),
      StatCard(
        title: 'Прострочено',
        count: state.statOverdue,
        icon: Icons.warning_amber_rounded,
        iconColor: AppColors.danger,
        iconBackgroundColor: AppColors.dangerContainer,
      ),
    ];

    if (isDesktop) {
      return Row(
        children: cards
            .map(
              (card) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                  child: card,
                ),
              ),
            )
            .toList(),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = (constraints.maxWidth - AppSpacing.md) / 2;
        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: cards.map((c) => SizedBox(width: width, child: c)).toList(),
        );
      },
    );
  }

  Widget _buildTodayTasksCard(BuildContext context, TasksLoaded state) {
    final todayTasks = state.todayTasks;
    final int totalCount = todayTasks.length;
    final int completedCount = todayTasks.where((t) => t.isCompleted).length;
    final double progress = totalCount > 0 ? completedCount / totalCount : 0.0;
    final int percentage = (progress * 100).toInt();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppSpacing.borderRadiusLg,
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppSpacing.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Шапка картки "На сьогодні"
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Text(
                      'На сьогодні',
                      style: AppTypography.h2,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Text(
                      '$totalCount завдання',
                      style: AppTypography.bodySmall,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    // Кнопка для ручного виклику RefreshIndicator
                    IconButton(
                      icon: const Icon(Icons.refresh, size: 20, color: AppColors.primary),
                      tooltip: 'Оновити (RefreshIndicator)',
                      onPressed: () {
                        _refreshIndicatorKey.currentState?.show();
                      },
                    ),
                  ],
                ),
                InkWell(
                  onTap: () => context.go('/tasks'),
                  borderRadius: AppSpacing.borderRadiusSm,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Усі завдання',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        const Icon(
                          Icons.chevron_right,
                          size: 16,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Список завдань з підтримкою RefreshIndicator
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
              child: todayTasks.isEmpty
                  ? ListView(
                      shrinkWrap: true,
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        Padding(
                          padding: EdgeInsets.all(AppSpacing.xxxl),
                          child: Center(
                            child: Text(
                              'Немає завдань на сьогодні',
                              style: AppTypography.subtitle,
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: todayTasks.length,
                      separatorBuilder: (context, index) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final task = todayTasks[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.sm,
                          ),
                          child: TaskCard(
                            task: task,
                            showDate: false,
                            onTap: () => context.go('/tasks/${task.id}'),
                            onEdit: () => context.go('/tasks/${task.id}/edit'),
                            onToggleComplete: () => _onToggleTaskComplete(task),
                            onDelete: () => _onDeleteTask(task),
                          ),
                        );
                      },
                    ),
            ),
          ),

          // Нижня плашка прогресу
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xxl,
              vertical: AppSpacing.lg,
            ),
            color: AppColors.primaryContainer.withValues(alpha: 0.5),
            child: Row(
              children: [
                const Icon(Icons.check, size: 18, color: AppColors.primary),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'Виконано $completedCount із $totalCount на сьогодні',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: ClipRRect(
                    borderRadius: AppSpacing.borderRadiusPill,
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: Colors.white,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Text(
                  '$percentage%',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverdueCard(BuildContext context, TasksLoaded state) {
    final task = state.overdueTask ?? MockData.overdueTask;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppSpacing.borderRadiusLg,
        border: Border.all(color: const Color(0xFFFBD5D5)),
        boxShadow: AppSpacing.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.danger,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'Потребує уваги',
                    style: AppTypography.h3.copyWith(color: AppColors.danger),
                  ),
                ],
              ),
              InkWell(
                onTap: () => context.go('/tasks'),
                child: Text(
                  'Усі прострочені',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.danger,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            task.title,
            style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CategoryBadge(label: task.category),
              Text(
                'Учора, 18:00',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.danger,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const PriorityChip(status: TaskStatus.overdue),
              SecondaryButton(
                label: 'Перенести',
                textColor: AppColors.primary,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Завдання перенесено')),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesSummaryCard(BuildContext context) {
    return BlocBuilder<CategoriesBloc, CategoriesState>(
      builder: (context, catState) {
        final categories = catState is CategoriesLoaded
            ? catState.categories.take(3).toList()
            : MockData.categories.take(3).toList();

        return Container(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppSpacing.borderRadiusLg,
            border: Border.all(color: AppColors.borderLight),
            boxShadow: AppSpacing.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Категорії',
                    style: AppTypography.h3,
                  ),
                  Text(
                    '${categories.length} категорії',
                    style: AppTypography.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: categories.length,
                separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  return CategoryCard(
                    category: categories[index],
                    showProgress: true,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
