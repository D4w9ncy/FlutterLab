import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/tasks/tasks_bloc.dart';
import '../../bloc/tasks/tasks_event.dart';
import '../../bloc/tasks/tasks_state.dart';
import '../../core/data/mock_data.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/danger_button.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/priority_chip.dart';
import '../../core/widgets/secondary_button.dart';

/// Екран деталей завдання згідно з макетом "Деталі завдання.png" із використанням BLoC (ЛР5)
class TaskDetailsScreen extends StatefulWidget {
  final String taskId;

  const TaskDetailsScreen({super.key, required this.taskId});

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  late TaskItem task;

  @override
  void initState() {
    super.initState();
    task = MockData.tasks.firstWhere(
      (t) => t.id == widget.taskId,
      orElse: () => MockData.tasks[2], // За замовчуванням "Помити посуд" як у макеті
    );
  }

  void _onComplete(TaskItem currentTask) {
    context.read<TasksBloc>().add(ToggleTaskStatusEvent(currentTask.id));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          currentTask.isCompleted ? 'Завдання повернено в роботу' : 'Завдання позначено як виконане',
        ),
      ),
    );
  }

  void _onDelete(TaskItem currentTask) {
    ConfirmDialog.show(
      context,
      title: 'Видалити завдання?',
      message: 'Цю дію неможливо скасувати.',
      confirmLabel: 'Видалити',
      onConfirm: () {
        context.read<TasksBloc>().add(DeleteTaskEvent(currentTask.id));
        context.go('/tasks');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TasksBloc, TasksState>(
      builder: (context, state) {
        TaskItem currentTask = task;
        if (state is TasksLoaded) {
          try {
            currentTask = state.allTasks.firstWhere((t) => t.id == widget.taskId);
          } catch (_) {}
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxxl,
            vertical: AppSpacing.xxl,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSpacing.maxFormWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Кнопка повернення "До списку завдань"
                  InkWell(
                    onTap: () => context.go('/tasks'),
                    borderRadius: AppSpacing.borderRadiusPill,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm,
                        horizontal: AppSpacing.xs,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.arrow_back,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            'До списку завдань',
                            style: AppTypography.button.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Картка деталей завдання
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.xxxl),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppSpacing.borderRadiusLg,
                      border: Border.all(color: AppColors.borderLight),
                      boxShadow: AppSpacing.cardShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Заголовок завдання
                        Text(
                          currentTask.title,
                          style: AppTypography.h1,
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // Статус та категорія
                        Wrap(
                          spacing: AppSpacing.md,
                          runSpacing: AppSpacing.sm,
                          children: [
                            PriorityChip(status: currentTask.status),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceMuted,
                                borderRadius: AppSpacing.borderRadiusPill,
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Text(
                                currentTask.category,
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xxl),

                        // Опис завдання
                        Text(
                          'Опис',
                          style: AppTypography.label.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          currentTask.description.isNotEmpty
                              ? currentTask.description
                              : 'Опис відсутній для цього завдання.',
                          style: AppTypography.body.copyWith(
                            color: AppColors.textPrimary,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxl),

                        // Строк виконання
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceMuted,
                            borderRadius: AppSpacing.borderRadiusMd,
                            border: Border.all(color: AppColors.borderLight),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(AppSpacing.sm),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryContainer,
                                  borderRadius: AppSpacing.borderRadiusMd,
                                ),
                                child: const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 20,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Строк виконання',
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    currentTask.formattedDeadline,
                                    style: AppTypography.bodySmall.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: currentTask.status == TaskStatus.overdue
                                          ? AppColors.danger
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxl),

                        // Кнопки зміни статусу (FR-12: "Почати" -> В процесі, "Виконано" -> Виконано)
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: currentTask.status == TaskStatus.inProgress
                                    ? null
                                    : () {
                                        context.read<TasksBloc>().add(StartTaskEvent(currentTask.id));
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Статус оновлено: В процесі')),
                                        );
                                      },
                                icon: const Icon(Icons.play_arrow_outlined, size: 18),
                                label: const Text('Почати'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.warning,
                                  side: BorderSide(
                                    color: currentTask.status == TaskStatus.inProgress
                                        ? AppColors.border
                                        : AppColors.warning,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: AppSpacing.borderRadiusPill,
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.lg),
                            Expanded(
                              child: PrimaryButton(
                                label: currentTask.isCompleted ? 'Виконано ✓' : 'Виконано',
                                icon: const Icon(Icons.check, size: 18, color: Colors.white),
                                onPressed: () => _onComplete(currentTask),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: AppSpacing.xxl),
                        const Divider(),
                        const SizedBox(height: AppSpacing.xl),

                        // Нижня панель дій: "Редагувати" та "Видалити"
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SecondaryButton(
                              label: 'Редагувати',
                              icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.primary),
                              textColor: AppColors.primary,
                              onPressed: () => context.go('/tasks/${currentTask.id}/edit'),
                            ),
                            DangerButton(
                              label: 'Видалити',
                              icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.danger),
                              isTextOnly: true,
                              onPressed: () => _onDelete(currentTask),
                            ),
                          ],
                        ),
                      ],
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
