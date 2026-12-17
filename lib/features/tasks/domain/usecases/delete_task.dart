import 'package:fpdart/fpdart.dart' show Either, Unit;

import 'package:gig_task_manager/core/error/failures.dart';
import 'package:gig_task_manager/core/usecase/usecase.dart';
import 'package:gig_task_manager/features/tasks/domain/repositories/task_repository.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/task_params.dart';

class DeleteTask implements UseCase<Unit, DeleteTaskParams> {
  const DeleteTask(this._repository);

  final TaskRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(DeleteTaskParams params) =>
      _repository.deleteTask(params.userId, params.taskId);
}
