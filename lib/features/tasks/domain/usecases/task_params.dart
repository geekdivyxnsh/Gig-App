import 'package:equatable/equatable.dart';

import 'package:gig_task_manager/features/tasks/domain/entities/task.dart';

class TaskParams extends Equatable {
  const TaskParams({required this.userId, required this.task});

  final String userId;
  final Task task;

  @override
  List<Object?> get props => [userId, task];
}

class DeleteTaskParams extends Equatable {
  const DeleteTaskParams({required this.userId, required this.taskId});

  final String userId;
  final String taskId;

  @override
  List<Object?> get props => [userId, taskId];
}
