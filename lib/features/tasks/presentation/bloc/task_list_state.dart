part of 'task_list_bloc.dart';

enum TaskListStatus { initial, loading, success, failure }

final class TaskListState extends Equatable {
  const TaskListState({
    this.status = TaskListStatus.initial,
    this.tasks = const [],
    // The jobs list opens on jobs still to do.
    this.filter = const TaskFilter(status: TaskStatusFilter.incomplete),
    this.errorMessage,
    this.lastDeletedTask,
  });

  final TaskListStatus status;

  /// Every task the user owns, unfiltered.
  final List<Task> tasks;
  final TaskFilter filter;

  /// One-off error to surface in a snackbar.
  final String? errorMessage;

  /// Kept so the user can undo a delete.
  final Task? lastDeletedTask;

  /// Tasks after filters/search, sorted by due date (earliest first).
  List<Task> get visibleTasks => filter.apply(tasks);

  int get pendingCount => tasks.where((t) => !t.isCompleted).length;

  int get completedCount => tasks.length - pendingCount;

  int overdueCount(DateTime now) =>
      tasks.where((t) => t.isOverdueAt(now)).length;

  TaskListState copyWith({
    TaskListStatus? status,
    List<Task>? tasks,
    TaskFilter? filter,
    ValueGetter<String?>? errorMessage,
    ValueGetter<Task?>? lastDeletedTask,
  }) {
    return TaskListState(
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
      filter: filter ?? this.filter,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      lastDeletedTask:
          lastDeletedTask != null ? lastDeletedTask() : this.lastDeletedTask,
    );
  }

  @override
  List<Object?> get props =>
      [status, tasks, filter, errorMessage, lastDeletedTask];
}
