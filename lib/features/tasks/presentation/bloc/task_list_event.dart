part of 'task_list_bloc.dart';

sealed class TaskListEvent extends Equatable {
  const TaskListEvent();

  @override
  List<Object?> get props => [];
}

/// Start listening to the user's tasks (also used to retry after an error).
final class TaskListSubscriptionRequested extends TaskListEvent {
  const TaskListSubscriptionRequested();
}

final class TaskListFilterChanged extends TaskListEvent {
  const TaskListFilterChanged(this.filter);

  final TaskFilter filter;

  @override
  List<Object?> get props => [filter];
}

final class TaskListSearchChanged extends TaskListEvent {
  const TaskListSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class TaskListCompletionToggled extends TaskListEvent {
  const TaskListCompletionToggled(this.task);

  final Task task;

  @override
  List<Object?> get props => [task];
}

final class TaskListTaskDeleted extends TaskListEvent {
  const TaskListTaskDeleted(this.task);

  final Task task;

  @override
  List<Object?> get props => [task];
}

final class TaskListUndoDeletionRequested extends TaskListEvent {
  const TaskListUndoDeletionRequested();
}

/// Rate a finished job 1–5 stars.
final class TaskListRatingChanged extends TaskListEvent {
  const TaskListRatingChanged(this.task, this.rating);

  final Task task;
  final int rating;

  @override
  List<Object?> get props => [task, rating];
}

/// Add a ready-made set of example jobs (for an empty, new account).
final class TaskListSampleJobsRequested extends TaskListEvent {
  const TaskListSampleJobsRequested(this.tasks);

  final List<Task> tasks;

  @override
  List<Object?> get props => [tasks];
}
