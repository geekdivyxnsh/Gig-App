import 'package:fpdart/fpdart.dart' show Either, Unit;

import 'package:gig_task_manager/core/error/failures.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task.dart';

abstract interface class TaskRepository {
  /// Live list of the user's tasks. Emits again on every change.
  Stream<Either<Failure, List<Task>>> watchTasks(String userId);

  /// Creates [task]. If it already has an id (e.g. undo delete) it is
  /// restored under that id. Returns the saved task with its id.
  Future<Either<Failure, Task>> addTask(String userId, Task task);

  Future<Either<Failure, Unit>> updateTask(String userId, Task task);

  Future<Either<Failure, Unit>> deleteTask(String userId, String taskId);
}
