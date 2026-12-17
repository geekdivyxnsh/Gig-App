import 'package:fpdart/fpdart.dart' show Either, Left;

import 'package:gig_task_manager/core/error/failures.dart';
import 'package:gig_task_manager/core/usecase/usecase.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task.dart';
import 'package:gig_task_manager/features/tasks/domain/repositories/task_repository.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/task_params.dart';
import 'package:gig_task_manager/features/tasks/domain/usecases/task_validation.dart';

class AddTask implements UseCase<Task, TaskParams> {
  const AddTask(this._repository);

  final TaskRepository _repository;

  @override
  Future<Either<Failure, Task>> call(TaskParams params) async {
    final invalid = TaskValidation.validate(params.task);
    if (invalid != null) return Left(invalid);
    return _repository.addTask(params.userId, params.task);
  }
}
