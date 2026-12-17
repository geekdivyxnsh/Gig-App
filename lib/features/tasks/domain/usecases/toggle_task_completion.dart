import 'package:fpdart/fpdart.dart' show Either;

import 'package:gig_task_manager/core/error/failures.dart';
import 'package:gig_task_manager/core/usecase/usecase.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task.dart';
import 'package:gig_task_manager/features/tasks/domain/repositories/task_repository.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/task_params.dart';

/// Flips a task between complete and incomplete. Returns the updated task.
class ToggleTaskCompletion implements UseCase<Task, TaskParams> {
  const ToggleTaskCompletion(this._repository);

  final TaskRepository _repository;

  @override
  Future<Either<Failure, Task>> call(TaskParams params) async {
    final updated =
        params.task.copyWith(isCompleted: !params.task.isCompleted);
    final result = await _repository.updateTask(params.userId, updated);
    return result.map((_) => updated);
  }
}
