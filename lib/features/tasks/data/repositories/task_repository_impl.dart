import 'package:fpdart/fpdart.dart' show Either, Left, Right, Unit, unit;

import 'package:gig_task_manager/core/error/exceptions.dart';
import 'package:gig_task_manager/core/error/failures.dart';
import 'package:gig_task_manager/features/tasks/data/datasources/task_remote_data_source.dart';
import 'package:gig_task_manager/features/tasks/data/models/task_model.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task.dart';
import 'package:gig_task_manager/features/tasks/domain/repositories/task_repository.dart';

class TaskRepositoryImpl implements TaskRepository {
  const TaskRepositoryImpl(this._remote);

  final TaskRemoteDataSource _remote;

  @override
  Stream<Either<Failure, List<Task>>> watchTasks(String userId) async* {
    try {
      await for (final tasks in _remote.watchTasks(userId)) {
        yield Right(tasks);
      }
    } on ServerException catch (e) {
      yield Left(ServerFailure(e.message));
    } catch (_) {
      yield const Left(ServerFailure('Could not load your tasks.'));
    }
  }

  @override
  Future<Either<Failure, Task>> addTask(String userId, Task task) =>
      _guard(() => _remote.addTask(userId, TaskModel.fromEntity(task)));

  @override
  Future<Either<Failure, Unit>> updateTask(String userId, Task task) =>
      _guard(() async {
        await _remote.updateTask(userId, TaskModel.fromEntity(task));
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> deleteTask(String userId, String taskId) =>
      _guard(() async {
        await _remote.deleteTask(userId, taskId);
        return unit;
      });

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(
        ServerFailure('Something went wrong. Please try again.'),
      );
    }
  }
}
