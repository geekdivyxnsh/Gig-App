import 'package:flutter_test/flutter_test.dart';

import 'package:gig_task_manager/features/earnings/domain/entities/earnings_profile.dart';
import 'package:gig_task_manager/features/earnings/domain/entities/earnings_report.dart';
import 'package:gig_task_manager/features/earnings/domain/usecases/earnings_profile_usecases.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/gig_platform.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task.dart';

import '../../helpers/fixtures.dart';

void main() {
  const profile = EarningsProfile(
    vehicle: VehicleType.petrolBike,
    costPerKm: 2,
    dailyGoal: 500,
  );
  final now = baseDate;

  EarningsReport report(List<Task> tasks, {EarningsProfile p = profile}) =>
      EarningsReport(tasks, profile: p, now: now);

  group('job value', () {
    test('net is payout minus distance times cost per km', () {
      final job = buildTask('a', payout: 100, distanceKm: 5);
      final value = report([]).valueOf(job);
      expect(value.fuelCost, 10);
      expect(value.net, 90);
      expect(value.netPerKm, 18);
    });

    test('is judged against the fallback until there is history', () {
      final r = report([]);
      expect(r.benchmarkNetPerKm, EarningsReport.fallbackNetPerKm);
      // 15/km net → good, 12/km → ok (≥ 70%), 5/km → low.
      expect(r.valueOf(buildTask('g', payout: 34, distanceKm: 2)).worth,
          JobWorth.good);
      expect(r.valueOf(buildTask('o', payout: 28, distanceKm: 2)).worth,
          JobWorth.ok);
      expect(r.valueOf(buildTask('l', payout: 14, distanceKm: 2)).worth,
          JobWorth.low);
    });

    test('is judged against the worker\'s own average once they have one', () {
      // Finished: 220 net over 10 km → 22/km benchmark.
      final r = report([
        buildTask('d', payout: 240, distanceKm: 10, isCompleted: true),
      ]);
      expect(r.benchmarkNetPerKm, 22);
      // 20/km is now only "OK".
      expect(r.valueOf(buildTask('x', payout: 44, distanceKm: 2)).worth,
          JobWorth.ok);
    });

    test('losing money is low, no payout is unrated, no distance is good', () {
      final r = report([]);
      expect(r.valueOf(buildTask('a', payout: 10, distanceKm: 8)).worth,
          JobWorth.low);
      expect(r.valueOf(buildTask('b', distanceKm: 3)).worth, isNull);
      final noRide = r.valueOf(buildTask('c', payout: 50));
      expect(noRide.worth, JobWorth.good);
      expect(noRide.netPerKm, isNull);
    });
  });

  group('totals and goal', () {
    final tasks = [
      buildTask('t1', dueInDays: 0, payout: 300, distanceKm: 20,
          isCompleted: true, platform: GigPlatform.swiggy),
      buildTask('t2', dueInDays: 0, payout: 160, distanceKm: 10,
          isCompleted: true, platform: GigPlatform.zepto),
      buildTask('y', dueInDays: -1, payout: 100, distanceKm: 5,
          isCompleted: true, platform: GigPlatform.zepto),
      buildTask('open', dueInDays: 0, payout: 999, distanceKm: 1),
    ];

    test('only finished jobs count', () {
      final r = report(tasks);
      expect(r.gross, 560);
      expect(r.fuelCost, 70);
      expect(r.net, 490);
    });

    test("today's progress and jobs left", () {
      final r = report(tasks);
      expect(r.todayNet, 400); // (300−40) + (160−20)
      expect(r.goalProgress, 0.8);
      expect(r.goalReached, isFalse);
      expect(r.remainingToGoal, 100);
      // Average net per job = 490 / 3 ≈ 163 → 1 more job.
      expect(r.jobsToGoal, 1);
    });

    test('goal reached and no goal', () {
      final reached = report(tasks, p: profile.copyWith(dailyGoal: 400));
      expect(reached.goalReached, isTrue);
      expect(reached.goalProgress, 1);
      expect(reached.jobsToGoal, isNull);

      final none = report(tasks, p: profile.copyWith(dailyGoal: 0));
      expect(none.goalProgress, 0);
      expect(none.jobsToGoal, isNull);
    });

    test('platforms ranked by net per km, with a comparison', () {
      final r = report(tasks);
      // Swiggy: 260/20 = 13/km. Zepto: (140 + 90)/15 ≈ 15.3/km.
      final ranked = r.netPerKmByPlatform;
      expect(ranked.map((e) => e.$1), [GigPlatform.zepto, GigPlatform.swiggy]);
      final c = r.platformComparison!;
      expect(c.best, GigPlatform.zepto);
      expect(c.percentMore, 18);
    });

    test('no comparison with a single platform', () {
      expect(report(tasks.take(1).toList()).platformComparison, isNull);
    });
  });

  group('settings validation', () {
    test('accepts sensible values and rejects out-of-range ones', () {
      expect(SaveEarningsProfile.validate(profile), isNull);
      expect(
        SaveEarningsProfile.validate(profile.copyWith(costPerKm: -1)),
        isNotNull,
      );
      expect(
        SaveEarningsProfile.validate(profile.copyWith(costPerKm: 51)),
        isNotNull,
      );
      expect(
        SaveEarningsProfile.validate(profile.copyWith(dailyGoal: 200000)),
        isNotNull,
      );
    });

    test('vehicle names round-trip with a safe default', () {
      expect(VehicleType.fromName('electric'), VehicleType.electric);
      expect(VehicleType.fromName('rocket'), VehicleType.petrolBike);
      expect(VehicleType.fromName(null), VehicleType.petrolBike);
    });
  });
}
