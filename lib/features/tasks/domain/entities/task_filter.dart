import 'package:equatable/equatable.dart';

import 'package:gig_task_manager/features/tasks/domain/entities/gig_platform.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_priority.dart';

enum TaskStatusFilter { all, incomplete, completed }

/// Pure filtering + sorting rules for the task list.
class TaskFilter extends Equatable {
  const TaskFilter({
    this.status = TaskStatusFilter.all,
    this.priorities = const <TaskPriority>{},
    this.platforms = const <GigPlatform>{},
    this.nearestFirst = false,
    this.query = '',
  });

  final TaskStatusFilter status;

  /// Empty set means "any priority".
  final Set<TaskPriority> priorities;

  /// Empty set means "any platform".
  final Set<GigPlatform> platforms;

  /// Sort by distance instead of due date.
  final bool nearestFirst;

  /// Free-text search on title and description.
  final String query;

  /// True when a priority, platform or sort filter is on. Status is a view
  /// choice (To do / Done / All), so it is not counted here.
  bool get hasActiveFilters =>
      priorities.isNotEmpty ||
      platforms.isNotEmpty ||
      nearestFirst;

  bool matches(Task task) {
    final statusMatches = switch (status) {
      TaskStatusFilter.all => true,
      TaskStatusFilter.incomplete => !task.isCompleted,
      TaskStatusFilter.completed => task.isCompleted,
    };
    if (!statusMatches) return false;

    if (priorities.isNotEmpty && !priorities.contains(task.priority)) {
      return false;
    }
    if (platforms.isNotEmpty && !platforms.contains(task.platform)) {
      return false;
    }

    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return task.title.toLowerCase().contains(q) ||
        task.description.toLowerCase().contains(q);
  }

  /// Returns matching tasks sorted by due date (earliest first), or by
  /// distance (nearest first) when [nearestFirst] is set.
  List<Task> apply(Iterable<Task> tasks) => tasks.where(matches).toList()
    ..sort(nearestFirst ? Task.compareByDistance : Task.compareByDueDate);

  TaskFilter copyWith({
    TaskStatusFilter? status,
    Set<TaskPriority>? priorities,
    Set<GigPlatform>? platforms,
    bool? nearestFirst,
    String? query,
  }) {
    return TaskFilter(
      status: status ?? this.status,
      priorities: priorities ?? this.priorities,
      platforms: platforms ?? this.platforms,
      nearestFirst: nearestFirst ?? this.nearestFirst,
      query: query ?? this.query,
    );
  }

  /// Keeps the status view and search text, resets everything else.
  TaskFilter cleared() => TaskFilter(status: status, query: query);

  @override
  List<Object?> get props =>
      [status, priorities, platforms, nearestFirst, query];
}
