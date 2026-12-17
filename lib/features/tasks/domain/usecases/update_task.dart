import 'package:fpdart/fpdart.dart' show Either, Left, Unit;

import 'package:gig_task_manager/core/error/failures.dart';
import 'package:gig_task_manager/core/usecase/usecase.dart';
import 'package:gig_task_manager/features/tasks/domain/repositories/task_repository.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/task_params.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/task_validation.dart';

class UpdateTask implements UseCase<Unit, TaskParams> {
  const UpdateTask(this._repository);

  final TaskRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(TaskParams params) async {
    final invalid = TaskValidation.validate(params.task);
    if (invalid != null) return Left(invalid);
    return _repository.updateTask(params.userId, params.task);
  }
}
