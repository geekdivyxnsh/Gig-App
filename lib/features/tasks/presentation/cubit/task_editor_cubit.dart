import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;

import 'package:gig_task_manager/core/error/failures.dart';
import 'package:gig_task_manager/core/presentation/submission_status.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/gig_platform.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_priority.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/add_task.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/task_params.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/update_task.dart';

/// Saves the create / edit task form.
class TaskEditorCubit extends Cubit<TaskEditorState> {
  TaskEditorCubit({
    required this.userId,
    required AddTask addTask,
    required UpdateTask updateTask,
    this.initialTask,
  })  : _addTask = addTask,
        _updateTask = updateTask,
        super(const TaskEditorState());

  final String userId;
  final Task? initialTask;
  final AddTask _addTask;
  final UpdateTask _updateTask;

  bool get isEditing => initialTask != null;

  Future<void> save({
    required String title,
    required String description,
    required DateTime dueDate,
    required TaskPriority priority,
    required bool isCompleted,
    required GigPlatform platform,
    required double payout,
    required double distanceKm,
    required int rating,
  }) async {
    if (state.status.isSubmitting) return;
    emit(const TaskEditorState(status: SubmissionStatus.submitting));

    final existing = initialTask;
    final Either<Failure, Task> result;

    if (existing == null) {
      result = await _addTask(
        TaskParams(
          userId: userId,
          task: Task(
            id: '',
            title: title.trim(),
            description: description.trim(),
            dueDate: dueDate,
            priority: priority,
            isCompleted: isCompleted,
            createdAt: DateTime.now(),
            platform: platform,
            payout: payout,
            distanceKm: distanceKm,
            rating: isCompleted ? rating : 0,
          ),
        ),
      );
    } else {
      final updated = existing.copyWith(
        title: title.trim(),
        description: description.trim(),
        dueDate: dueDate,
        priority: priority,
        isCompleted: isCompleted,
        platform: platform,
        payout: payout,
        distanceKm: distanceKm,
        rating: isCompleted ? rating : 0,
      );
      result = (await _updateTask(TaskParams(userId: userId, task: updated)))
          .map((_) => updated);
    }

    if (isClosed) return;
    emit(
      result.fold(
        (failure) => TaskEditorState(
          status: SubmissionStatus.failure,
          errorMessage: failure.message,
        ),
        (_) => const TaskEditorState(status: SubmissionStatus.success),
      ),
    );
  }
}

class TaskEditorState extends Equatable {
  const TaskEditorState({
    this.status = SubmissionStatus.initial,
    this.errorMessage,
  });

  final SubmissionStatus status;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, errorMessage];
}
