import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:gig_task_manager/core/theme/app_colors.dart';
import 'package:gig_task_manager/features/earnings/domain/entities/earnings_report.dart';
import 'package:gig_task_manager/features/earnings/presentation/widgets/real_earnings_widgets.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/gig_platform.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task.dart';
import 'package:gig_task_manager/features/tasks/presentation/utils/task_ui.dart';
import 'package:gig_task_manager/features/tasks/presentation/widgets/gig_widgets.dart';

/// A compact job row: tap the circle to complete, tap the row to edit,
/// swipe left to delete. Finished jobs fade out and, when [onRate] is
/// given, show tappable stars.
class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onTap,
    required this.onDelete,
    this.onRate,
    this.value,
  });

  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final ValueChanged<int>? onRate;

  /// Real Earnings view of this job (net payout and "worth it" badge).
  final JobValue? value;

  @override
  Widget build(BuildContext context) {
    final isOverdue = task.isOverdueAt(DateTime.now());
    final done = task.isCompleted;
    final radius = BorderRadius.circular(14);

    final meta = [
      if (isOverdue) 'Overdue',
      DateFormat('d MMM, h:mm a').format(task.dueDate),
      if (task.distanceKm > 0) GigFormat.distance(task.distanceKm),
      if (task.payout > 0)
        value != null && value!.fuelCost > 0
            ? '${GigFormat.rupees(task.payout)} → ${EarningsFormat.rupees(value!.net)} net'
            : GigFormat.rupees(task.payout),
    ].join('  ·  ');

    final content = Row(
      children: [
        CompletionCheck(isCompleted: done, onPressed: onToggle),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  task.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: done ? AppColors.textSecondary : AppColors.textPrimary,
                    decoration: done ? TextDecoration.lineThrough : null,
                    decorationColor: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: isOverdue ? AppColors.danger : AppColors.textSecondary,
                  ),
                ),
                if (!done && value?.worth != null) ...[
                  const SizedBox(height: 5),
                  WorthBadge(worth: value!.worth!, netPerKm: value!.netPerKm),
                ],
                if (done && onRate != null) ...[
                  const SizedBox(height: 4),
                  StarRating(
                    rating: task.rating.toDouble(),
                    onChanged: onRate,
                    size: 18,
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        if (task.platform != GigPlatform.other) ...[
          _Tag(
            label: task.platform.label,
            color: task.platform.color,
            faded: done,
          ),
          const SizedBox(width: 6),
        ],
        _Tag(
          label: task.priority.label,
          color: task.priority.color,
          faded: done,
          semanticsLabel: '${task.priority.label} priority',
        ),
        const SizedBox(width: 12),
      ],
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Dismissible(
        key: ValueKey('task-${task.id}'),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => onDelete(),
        // Like the reference: the row slides left to reveal a round button.
        background: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.danger,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.danger.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.delete_outline_rounded,
                  color: Colors.white, size: 20),
            ),
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: radius,
            border: isOverdue
                ? Border.all(color: AppColors.danger.withValues(alpha: 0.3))
                : null,
            boxShadow: done
                ? null
                : [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: radius,
              onTap: onTap,
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

/// Small filled pill, like "Work" / "Personal" in the reference.
class _Tag extends StatelessWidget {
  const _Tag({
    required this.label,
    required this.color,
    this.faded = false,
    this.semanticsLabel,
  });

  final String label;
  final Color color;
  final bool faded;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel ?? label,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: faded ? color.withValues(alpha: 0.12) : color,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: faded ? color.withValues(alpha: 0.6) : Colors.white,
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Round checkbox with a 48px tap target.
class CompletionCheck extends StatelessWidget {
  const CompletionCheck({
    super.key,
    required this.isCompleted,
    required this.onPressed,
  });

  final bool isCompleted;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      checked: isCompleted,
      label: isCompleted ? 'Mark as not done' : 'Mark as done',
      child: InkResponse(
        onTap: onPressed,
        radius: 24,
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted ? AppColors.success : Colors.transparent,
                border: Border.all(
                  color: isCompleted ? AppColors.success : AppColors.primary,
                  width: 2,
                ),
              ),
              child: isCompleted
                  ? const Icon(Icons.check_rounded, size: 13, color: Colors.white)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
