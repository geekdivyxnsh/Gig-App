import 'package:gig_task_manager/features/tasks/domain/entities/gig_platform.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_priority.dart';

/// Example jobs spread over today, tomorrow and this week, so a new account
/// can see what the list looks like. All are new (no id) and saved normally.
List<Task> buildSampleJobs(DateTime now) {
  DateTime at(int days, int hour, [int minute = 0]) =>
      DateTime(now.year, now.month, now.day + days, hour, minute);

  Task job(
    String title,
    String description,
    DateTime due,
    GigPlatform platform,
    TaskPriority priority, {
    double payout = 0,
    double km = 0,
    bool done = false,
    int rating = 0,
  }) =>
      Task(
        id: '',
        title: title,
        description: description,
        dueDate: due,
        priority: priority,
        platform: platform,
        payout: payout,
        distanceKm: km,
        isCompleted: done,
        rating: done ? rating : 0,
        createdAt: now,
      );

  return [
    // Done earlier today.
    job('Morning grocery run', 'Sector 21 dark store, 3 orders',
        at(0, 8, 30), GigPlatform.blinkit, TaskPriority.medium,
        payout: 180, km: 4.2, done: true, rating: 4),
    // Today.
    job('Deliver order #4521', 'Milk, bread and eggs to Green Park',
        at(0, 19), GigPlatform.blinkit, TaskPriority.high,
        payout: 65, km: 2.4),
    job('Evening peak slot', 'Log in 7–10 PM for surge bonus',
        at(0, 21), GigPlatform.zepto, TaskPriority.medium,
        payout: 350, km: 6),
    // Tomorrow.
    job('Lunch rush deliveries', 'Stay near the mall hub',
        at(1, 12, 30), GigPlatform.swiggy, TaskPriority.high,
        payout: 420, km: 8.5),
    job('Pick up rain jacket', 'From the partner hub, bring ID',
        at(1, 16), GigPlatform.zomato, TaskPriority.low,
        km: 3.1),
    job('Zepto store pickup', 'Store #12, 5 orders',
        at(1, 18), GigPlatform.zepto, TaskPriority.medium,
        payout: 240, km: 1.8),
    // This week.
    job('Bike service', 'Oil change and brake check',
        at(3, 10), GigPlatform.other, TaskPriority.medium),
    job('Weekend bonus target', 'Complete 25 orders for ₹500 bonus',
        at(5, 22), GigPlatform.blinkit, TaskPriority.high,
        payout: 500),
  ];
}
