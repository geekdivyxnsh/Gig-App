import 'package:gig_task_manager/features/tasks/domain/entities/gig_platform.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_priority.dart';

final baseDate = DateTime(2026, 12, 16, 10);

Task buildTask(
  String id, {
  int dueInDays = 0,
  TaskPriority priority = TaskPriority.medium,
  bool isCompleted = false,
  String? title,
  String description = '',
  GigPlatform platform = GigPlatform.other,
  double payout = 0,
  double distanceKm = 0,
  int rating = 0,
}) {
  return Task(
    id: id,
    title: title ?? 'Task $id',
    description: description,
    dueDate: baseDate.add(Duration(days: dueInDays)),
    priority: priority,
    isCompleted: isCompleted,
    createdAt: baseDate,
    platform: platform,
    payout: payout,
    distanceKm: distanceKm,
    rating: rating,
  );
}
