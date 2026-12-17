import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;

import 'package:gig_task_manager/core/error/failures.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_filter.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/add_task.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/delete_task.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/task_params.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/toggle_task_completion.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/update_task.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/watch_tasks.dart';

part 'task_list_event.dart';
part 'task_list_state.dart';

/// Owns the signed-in user's task list: live updates, filters, completion
/// toggles and deletion (with undo). Mutations are optimistic — the UI
/// updates immediately and is rolled back if the backend rejects them.
class TaskListBloc extends Bloc<TaskListEvent, TaskListState> {
  TaskListBloc({
    required this.userId,
    required WatchTasks watchTasks,
    required AddTask addTask,
    required DeleteTask deleteTask,
    required ToggleTaskCompletion toggleTaskCompletion,
    required UpdateTask updateTask,
  })  : _watchTasks = watchTasks,
        _addTask = addTask,
        _deleteTask = deleteTask,
        _toggleTaskCompletion = toggleTaskCompletion,
        _updateTask = updateTask,
        super(const TaskListState()) {
    on<TaskListSubscriptionRequested>(_onSubscriptionRequested);
    on<TaskListFilterChanged>(_onFilterChanged);
    on<TaskListSearchChanged>(_onSearchChanged);
    on<TaskListCompletionToggled>(_onCompletionToggled);
    on<TaskListTaskDeleted>(_onTaskDeleted);
    on<TaskListUndoDeletionRequested>(_onUndoDeletionRequested);
    on<TaskListRatingChanged>(_onRatingChanged);
    on<TaskListSampleJobsRequested>(_onSampleJobsRequested);
  }

  final String userId;
  final WatchTasks _watchTasks;
  final AddTask _addTask;
  final DeleteTask _deleteTask;
  final ToggleTaskCompletion _toggleTaskCompletion;
  final UpdateTask _updateTask;

  Future<void> _onSubscriptionRequested(
    TaskListSubscriptionRequested event,
    Emitter<TaskListState> emit,
  ) async {
    emit(state.copyWith(status: TaskListStatus.loading, errorMessage: () => null));

    await emit.forEach<Either<Failure, List<Task>>>(
      _watchTasks(userId),
      onData: (result) => result.fold(
        (failure) => state.copyWith(
          status: state.tasks.isEmpty ? TaskListStatus.failure : state.status,
          errorMessage: () => failure.message,
        ),
        (tasks) => state.copyWith(
          status: TaskListStatus.success,
          tasks: tasks,
          errorMessage: () => null,
        ),
      ),
    );
  }

  void _onFilterChanged(
    TaskListFilterChanged event,
    Emitter<TaskListState> emit,
  ) {
    emit(state.copyWith(filter: event.filter.copyWith(query: state.filter.query)));
  }

  void _onSearchChanged(
    TaskListSearchChanged event,
    Emitter<TaskListState> emit,
  ) {
    emit(state.copyWith(filter: state.filter.copyWith(query: event.query)));
  }

  Future<void> _onCompletionToggled(
    TaskListCompletionToggled event,
    Emitter<TaskListState> emit,
  ) async {
    final original = event.task;
    final toggled = original.copyWith(isCompleted: !original.isCompleted);
    emit(state.copyWith(tasks: _replace(state.tasks, toggled)));

    final result = await _toggleTaskCompletion(
      TaskParams(userId: userId, task: original),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          tasks: _replace(state.tasks, original),
          errorMessage: () => failure.message,
        ),
      ),
      (_) {},
    );
  }

  Future<void> _onTaskDeleted(
    TaskListTaskDeleted event,
    Emitter<TaskListState> emit,
  ) async {
    final task = event.task;
    emit(
      state.copyWith(
        tasks: state.tasks.where((t) => t.id != task.id).toList(),
        lastDeletedTask: () => task,
      ),
    );

    final result = await _deleteTask(
      DeleteTaskParams(userId: userId, taskId: task.id),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          tasks: [...state.tasks.where((t) => t.id != task.id), task],
          lastDeletedTask: () => null,
          errorMessage: () => failure.message,
        ),
      ),
      (_) {},
    );
  }

  Future<void> _onUndoDeletionRequested(
    TaskListUndoDeletionRequested event,
    Emitter<TaskListState> emit,
  ) async {
    final task = state.lastDeletedTask;
    if (task == null) return;

    emit(
      state.copyWith(
        tasks: [...state.tasks.where((t) => t.id != task.id), task],
        lastDeletedTask: () => null,
      ),
    );

    // Restores the task under its original id.
    final result = await _addTask(TaskParams(userId: userId, task: task));

    result.fold(
      (failure) => emit(
        state.copyWith(
          tasks: state.tasks.where((t) => t.id != task.id).toList(),
          errorMessage: () => failure.message,
        ),
      ),
      (_) {},
    );
  }

  Future<void> _onRatingChanged(
    TaskListRatingChanged event,
    Emitter<TaskListState> emit,
  ) async {
    final original = event.task;
    final rated = original.copyWith(rating: event.rating);
    emit(state.copyWith(tasks: _replace(state.tasks, rated)));

    final result = await _updateTask(TaskParams(userId: userId, task: rated));

    result.fold(
      (failure) => emit(
        state.copyWith(
          tasks: _replace(state.tasks, original),
          errorMessage: () => failure.message,
        ),
      ),
      (_) {},
    );
  }

  /// Saves each example job; the live stream then shows them in the list.
  Future<void> _onSampleJobsRequested(
    TaskListSampleJobsRequested event,
    Emitter<TaskListState> emit,
  ) async {
    final results = await Future.wait(
      event.tasks.map((task) => _addTask(TaskParams(userId: userId, task: task))),
    );
    for (final result in results) {
      if (result.isLeft()) {
        result.fold(
          (failure) => emit(state.copyWith(errorMessage: () => failure.message)),
          (_) {},
        );
        return;
      }
    }
  }

  static List<Task> _replace(List<Task> tasks, Task updated) => [
        for (final t in tasks) t.id == updated.id ? updated : t,
      ];
}
