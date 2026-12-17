import 'package:fpdart/fpdart.dart' show Either;

import 'package:gig_task_manager/core/error/failures.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task.dart';
import 'package:gig_task_manager/features/tasks/domain/repositories/task_repository.dart';

class WatchTasks {
  const WatchTasks(this._repository);

  final TaskRepository _repository;

  Stream<Either<Failure, List<Task>>> call(String userId) =>
      _repository.watchTasks(userId);
}
