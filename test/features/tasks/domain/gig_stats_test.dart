import 'package:flutter_test/flutter_test.dart';

import 'package:gig_task_manager/features/tasks/domain/entities/gig_platform.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/gig_stats.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_filter.dart';

import '../../../helpers/fixtures.dart';

void main() {
  final tasks = [
    buildTask('b1', isCompleted: true, platform: GigPlatform.blinkit,
        payout: 120, distanceKm: 2, rating: 5),
    buildTask('b2', dueInDays: -2, isCompleted: true,
        platform: GigPlatform.blinkit, payout: 80, rating: 3),
    buildTask('z1', dueInDays: -1, isCompleted: true,
        platform: GigPlatform.zepto, payout: 300, distanceKm: 4),
    buildTask('z2', dueInDays: -10, isCompleted: true,
        platform: GigPlatform.zepto, payout: 50, rating: 4),
    buildTask('u1', dueInDays: 1, platform: GigPlatform.zepto,
        payout: 90, distanceKm: 6.5),
    buildTask('u2', dueInDays: 2, payout: 40, distanceKm: 0.8),
  ];

  group('GigStats', () {
    final stats = GigStats(tasks, now: baseDate);

    test('splits jobs and sums payouts', () {
      expect(stats.done.length, 4);
      expect(stats.upcoming.length, 2);
      expect(stats.earned, 550);
      expect(stats.pendingPayout, 130);
      expect(stats.upcomingKm, 7.3);
      expect(stats.todayEarned, 120);
    });

    test('last 7 days ignores older jobs; today is last', () {
      expect(stats.lastSevenDays, [0, 0, 0, 0, 80, 300, 120]);
      expect(stats.thisWeekEarned, 500);
    });

    test('earnings by platform, largest first', () {
      expect(stats.earnedByPlatform, [
        (GigPlatform.zepto, 350.0),
        (GigPlatform.blinkit, 200.0),
      ]);
    });

    test('ratings: average, distribution, per platform, unrated', () {
      expect(stats.averageRating, 4);
      expect(stats.ratingDistribution, [0, 0, 1, 1, 1]);
      expect(stats.ratingByPlatform, [
        (GigPlatform.blinkit, 4.0, 2),
        (GigPlatform.zepto, 4.0, 1),
      ]);
      expect(stats.unrated.map((t) => t.id), ['z1']);
    });

    test('no ratings gives a 0 average', () {
      expect(GigStats([buildTask('x', isCompleted: true)]).averageRating, 0);
    });
  });

  group('TaskFilter gig options', () {
    List<String> ids(TaskFilter f) => f.apply(tasks).map((t) => t.id).toList();

    test('filters by platform', () {
      expect(
        ids(const TaskFilter(platforms: {GigPlatform.blinkit})),
        ['b2', 'b1'],
      );
    });

    test('nearest first sorts by distance', () {
      expect(
        ids(const TaskFilter(
          status: TaskStatusFilter.incomplete,
          nearestFirst: true,
        )),
        ['u2', 'u1'],
      );
    });

    test('platform and nearest-first count as active and are cleared', () {
      const f = TaskFilter(
        platforms: {GigPlatform.zepto},
        nearestFirst: true,
        query: 'q',
      );
      expect(f.hasActiveFilters, isTrue);
      expect(f.cleared(), const TaskFilter(query: 'q'));
    });
  });
}
