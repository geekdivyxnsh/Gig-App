import 'package:gig_task_manager/features/tasks/domain/entities/gig_platform.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task.dart';

/// Earnings and rating figures derived from the user's jobs. Pure Dart, so
/// it is easy to test. A finished job counts as paid on its due date.
class GigStats {
  GigStats(Iterable<Task> tasks, {DateTime? now})
      : now = now ?? DateTime.now(),
        upcoming = tasks.where((t) => !t.isCompleted).toList(),
        done = tasks.where((t) => t.isCompleted).toList();

  final DateTime now;
  final List<Task> upcoming;
  final List<Task> done;

  double get earned => _sum(done, (t) => t.payout);

  double get pendingPayout => _sum(upcoming, (t) => t.payout);

  double get upcomingKm => _sum(upcoming, (t) => t.distanceKm);

  double get doneKm => _sum(done, (t) => t.distanceKm);

  int get overdueCount => upcoming.where((t) => t.isOverdueAt(now)).length;

  int get todayCount => upcoming.where((t) => _sameDay(t.dueDate, now)).length;

  double get todayEarned =>
      _sum(done.where((t) => _sameDay(t.dueDate, now)), (t) => t.payout);

  /// Earnings for each of the last 7 days, oldest first (index 6 = today).
  List<double> get lastSevenDays {
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(7, (i) {
      final day = today.subtract(Duration(days: 6 - i));
      return _sum(done.where((t) => _sameDay(t.dueDate, day)), (t) => t.payout);
    });
  }

  double get thisWeekEarned => lastSevenDays.fold(0, (a, b) => a + b);

  /// Earned per platform, largest first; platforms with no earnings are left
  /// out.
  List<(GigPlatform, double)> get earnedByPlatform {
    final totals = <GigPlatform, double>{};
    for (final t in done) {
      totals[t.platform] = (totals[t.platform] ?? 0) + t.payout;
    }
    return totals.entries
        .where((e) => e.value > 0)
        .map((e) => (e.key, e.value))
        .toList()
      ..sort((a, b) => b.$2.compareTo(a.$2));
  }

  List<Task> get rated => done.where((t) => t.isRated).toList();

  List<Task> get unrated => done.where((t) => !t.isRated).toList()
    ..sort((a, b) => b.dueDate.compareTo(a.dueDate));

  /// Average rating, or 0 when nothing is rated.
  double get averageRating {
    final r = rated;
    if (r.isEmpty) return 0;
    return r.fold<int>(0, (a, t) => a + t.rating) / r.length;
  }

  /// How many jobs got each star count; index 0 = 1 star … index 4 = 5 stars.
  List<int> get ratingDistribution {
    final counts = List.filled(5, 0);
    for (final t in rated) {
      counts[t.rating - 1]++;
    }
    return counts;
  }

  /// Average rating per platform, best first; ties go to the platform with
  /// more rated jobs.
  List<(GigPlatform, double, int)> get ratingByPlatform {
    final groups = <GigPlatform, List<int>>{};
    for (final t in rated) {
      groups.putIfAbsent(t.platform, () => []).add(t.rating);
    }
    return groups.entries
        .map((e) => (
              e.key,
              e.value.reduce((a, b) => a + b) / e.value.length,
              e.value.length,
            ))
        .toList()
      ..sort((a, b) {
        final byAverage = b.$2.compareTo(a.$2);
        return byAverage != 0 ? byAverage : b.$3.compareTo(a.$3);
      });
  }

  static double _sum(Iterable<Task> tasks, double Function(Task) value) =>
      tasks.fold(0, (total, t) => total + value(t));

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
