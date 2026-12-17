import 'package:equatable/equatable.dart';

import 'package:gig_task_manager/features/tasks/domain/entities/gig_platform.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_priority.dart';

/// A gig job (delivery, pickup, shift…).
class Task extends Equatable {
  const Task({
    required this.id,
    required this.title,
    this.description = '',
    required this.dueDate,
    this.priority = TaskPriority.medium,
    this.isCompleted = false,
    required this.createdAt,
    this.platform = GigPlatform.other,
    this.payout = 0,
    this.distanceKm = 0,
    this.rating = 0,
  });

  /// Empty until the task has been saved for the first time.
  final String id;
  final String title;
  final String description;
  final DateTime dueDate;
  final TaskPriority priority;
  final bool isCompleted;
  final DateTime createdAt;

  /// Platform the job comes from (Blinkit, Zepto…).
  final GigPlatform platform;

  /// Expected or earned payout, in rupees.
  final double payout;

  /// Distance to the pickup / drop location, in kilometres.
  final double distanceKm;

  /// The worker's 1–5 rating of a finished job; 0 means not rated yet.
  final int rating;

  bool get isNew => id.isEmpty;

  bool get isRated => rating > 0;

  bool isOverdueAt(DateTime now) => !isCompleted && dueDate.isBefore(now);

  /// Earliest due date first; ties go to the higher priority, then the
  /// task created first.
  static int compareByDueDate(Task a, Task b) {
    final byDate = a.dueDate.compareTo(b.dueDate);
    if (byDate != 0) return byDate;
    final byPriority = b.priority.index.compareTo(a.priority.index);
    if (byPriority != 0) return byPriority;
    return a.createdAt.compareTo(b.createdAt);
  }

  /// Nearest first; ties fall back to [compareByDueDate].
  static int compareByDistance(Task a, Task b) {
    final byDistance = a.distanceKm.compareTo(b.distanceKm);
    return byDistance != 0 ? byDistance : compareByDueDate(a, b);
  }

  Task copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dueDate,
    TaskPriority? priority,
    bool? isCompleted,
    DateTime? createdAt,
    GigPlatform? platform,
    double? payout,
    double? distanceKm,
    int? rating,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      platform: platform ?? this.platform,
      payout: payout ?? this.payout,
      distanceKm: distanceKm ?? this.distanceKm,
      rating: rating ?? this.rating,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        dueDate,
        priority,
        isCompleted,
        createdAt,
        platform,
        payout,
        distanceKm,
        rating,
      ];
}
