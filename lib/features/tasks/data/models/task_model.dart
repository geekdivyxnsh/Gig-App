import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:gig_task_manager/features/tasks/domain/entities/gig_platform.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_priority.dart';

/// Firestore representation of a [Task].
class TaskModel extends Task {
  const TaskModel({
    required super.id,
    required super.title,
    super.description,
    required super.dueDate,
    super.priority,
    super.isCompleted,
    required super.createdAt,
    super.platform,
    super.payout,
    super.distanceKm,
    super.rating,
  });

  factory TaskModel.fromEntity(Task task) => TaskModel(
        id: task.id,
        title: task.title,
        description: task.description,
        dueDate: task.dueDate,
        priority: task.priority,
        isCompleted: task.isCompleted,
        createdAt: task.createdAt,
        platform: task.platform,
        payout: task.payout,
        distanceKm: task.distanceKm,
        rating: task.rating,
      );

  /// Documents saved before the gig fields existed load with defaults.
  factory TaskModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final now = DateTime.now();
    return TaskModel(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      dueDate: _toDate(data['dueDate']) ?? now,
      priority: TaskPriority.fromName(data['priority'] as String?),
      isCompleted: data['isCompleted'] as bool? ?? false,
      createdAt: _toDate(data['createdAt']) ?? now,
      platform: GigPlatform.fromName(data['platform'] as String?),
      payout: (data['payout'] as num?)?.toDouble() ?? 0,
      distanceKm: (data['distanceKm'] as num?)?.toDouble() ?? 0,
      rating: (data['rating'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'title': title.trim(),
        'description': description.trim(),
        'dueDate': Timestamp.fromDate(dueDate),
        'priority': priority.name,
        'isCompleted': isCompleted,
        'createdAt': Timestamp.fromDate(createdAt),
        'platform': platform.name,
        'payout': payout,
        'distanceKm': distanceKm,
        'rating': rating,
        'updatedAt': FieldValue.serverTimestamp(),
      };

  static DateTime? _toDate(Object? value) =>
      value is Timestamp ? value.toDate() : null;
}
