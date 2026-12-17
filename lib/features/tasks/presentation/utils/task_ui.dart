import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:gig_task_manager/core/theme/app_colors.dart';
import 'package:gig_task_manager/core/utils/date_x.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/gig_platform.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_filter.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_priority.dart';

extension TaskPriorityUi on TaskPriority {
  String get label => switch (this) {
        TaskPriority.low => 'Low',
        TaskPriority.medium => 'Medium',
        TaskPriority.high => 'High',
      };

  Color get color => switch (this) {
        TaskPriority.low => AppColors.success,
        TaskPriority.medium => AppColors.warning,
        TaskPriority.high => AppColors.danger,
      };
}

/// Text badge colours per platform. These are plain colour tags, not logos.
extension GigPlatformUi on GigPlatform {
  String get label => switch (this) {
        GigPlatform.blinkit => 'Blinkit',
        GigPlatform.zepto => 'Zepto',
        GigPlatform.swiggy => 'Swiggy',
        GigPlatform.zomato => 'Zomato',
        GigPlatform.other => 'Other',
      };

  /// Strong colour used for text, dots and bars.
  Color get color => switch (this) {
        GigPlatform.blinkit => const Color(0xFF2E7D32),
        GigPlatform.zepto => const Color(0xFF7B2FBE),
        GigPlatform.swiggy => const Color(0xFFF2711C),
        GigPlatform.zomato => const Color(0xFFD7263D),
        GigPlatform.other => AppColors.primary,
      };

  /// Pale background behind the label.
  Color get tint => color.withValues(alpha: 0.12);

  IconData get icon => switch (this) {
        GigPlatform.blinkit => Icons.shopping_basket_rounded,
        GigPlatform.zepto => Icons.bolt_rounded,
        GigPlatform.swiggy => Icons.delivery_dining_rounded,
        GigPlatform.zomato => Icons.restaurant_rounded,
        GigPlatform.other => Icons.work_outline_rounded,
      };
}

abstract final class GigFormat {
  static final _rupees =
      NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
  static final _rupeesExact =
      NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);

  /// "₹1,250" (or "₹1,250.50" when there are paise).
  static String rupees(double amount) => amount == amount.roundToDouble()
      ? _rupees.format(amount)
      : _rupeesExact.format(amount);

  /// "₹1.2k" for chart labels.
  static String rupeesShort(double amount) {
    if (amount >= 100000) return '₹${(amount / 100000).toStringAsFixed(1)}L';
    if (amount >= 1000) return '₹${(amount / 1000).toStringAsFixed(1)}k';
    return '₹${amount.round()}';
  }

  /// "800 m", "2.4 km", "12 km".
  static String distance(double km) {
    if (km <= 0) return '—';
    if (km < 1) return '${(km * 1000).round()} m';
    if (km < 10) return '${km.toStringAsFixed(1)} km';
    return '${km.round()} km';
  }
}

extension TaskStatusFilterUi on TaskStatusFilter {
  String get label => switch (this) {
        TaskStatusFilter.all => 'All',
        TaskStatusFilter.incomplete => 'Pending',
        TaskStatusFilter.completed => 'Completed',
      };
}

/// Date buckets used to group the (already sorted) list.
enum TaskSection {
  earlier('Earlier'),
  today('Today'),
  tomorrow('Tomorrow'),
  thisWeek('This week'),
  later('Later');

  const TaskSection(this.label);

  final String label;

  static TaskSection of(DateTime dueDate, DateTime now) {
    final days = dueDate.calendarDaysFrom(now);
    if (days < 0) return TaskSection.earlier;
    if (days == 0) return TaskSection.today;
    if (days == 1) return TaskSection.tomorrow;
    if (days < 7) return TaskSection.thisWeek;
    return TaskSection.later;
  }
}

sealed class TaskListItem {
  const TaskListItem();
}

final class SectionHeaderItem extends TaskListItem {
  const SectionHeaderItem(this.section, this.count);

  final TaskSection section;
  final int count;
}

final class TaskItem extends TaskListItem {
  const TaskItem(this.task);

  final Task task;
}

/// Flattens tasks sorted by due date into headers + rows. Because sections
/// follow date order, the overall due-date ordering is preserved.
List<TaskListItem> buildSectionedItems(List<Task> sortedTasks, DateTime now) {
  final groups = <TaskSection, List<Task>>{};
  for (final task in sortedTasks) {
    groups.putIfAbsent(TaskSection.of(task.dueDate, now), () => []).add(task);
  }

  return [
    for (final section in TaskSection.values)
      if (groups[section] case final tasks?) ...[
        SectionHeaderItem(section, tasks.length),
        ...tasks.map(TaskItem.new),
      ],
  ];
}
