import 'package:equatable/equatable.dart';

import 'package:gig_task_manager/core/utils/date_x.dart';
import 'package:gig_task_manager/features/earnings/domain/entities/earnings_profile.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/gig_platform.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task.dart';

/// Is a job worth taking, compared with what the worker usually makes per km?
enum JobWorth { good, ok, low }

/// What one job is really worth after running costs.
class JobValue extends Equatable {
  const JobValue({
    required this.gross,
    required this.fuelCost,
    this.netPerKm,
    this.worth,
  });

  final double gross;
  final double fuelCost;

  /// Net rupees per km; null when the job has no distance.
  final double? netPerKm;

  /// Null when the job has no payout to judge.
  final JobWorth? worth;

  double get net => gross - fuelCost;

  @override
  List<Object?> get props => [gross, fuelCost, netPerKm, worth];
}

/// Pure "Real Earnings" maths over the worker's jobs and settings.
///
/// Net = payout − distance × cost per km. A job is judged against the
/// worker's own average net ₹/km from finished jobs, so "Good" means
/// "better than you usually make".
class EarningsReport {
  EarningsReport(
    Iterable<Task> tasks, {
    required this.profile,
    required DateTime now,
  })  : _now = now,
        _done = tasks
            .where((t) => t.isCompleted && (t.payout > 0 || t.distanceKm > 0))
            .toList(growable: false);

  /// Used to judge jobs until the worker has finished some of their own.
  static const fallbackNetPerKm = 15.0;

  /// A job at 70%+ of the benchmark is "OK"; below that it's "Low".
  static const okShare = 0.7;

  final EarningsProfile profile;
  final DateTime _now;
  final List<Task> _done;

  double fuelCostOf(Task task) => task.distanceKm * profile.costPerKm;

  double netOf(Task task) => task.payout - fuelCostOf(task);

  // ---- Totals over finished jobs -------------------------------------------

  double get gross => _sum(_done, (t) => t.payout);

  double get fuelCost => _sum(_done, fuelCostOf);

  double get net => gross - fuelCost;

  /// Worker's average net ₹/km over finished jobs with a payout and distance.
  double? get averageNetPerKm => _netPerKm(_done);

  /// What each job is compared with.
  double get benchmarkNetPerKm {
    final average = averageNetPerKm;
    return average != null && average > 0 ? average : fallbackNetPerKm;
  }

  // ---- One job ---------------------------------------------------------------

  JobValue valueOf(Task task) {
    final fuel = fuelCostOf(task);
    final net = task.payout - fuel;
    final perKm = task.distanceKm > 0 ? net / task.distanceKm : null;
    return JobValue(
      gross: task.payout,
      fuelCost: fuel,
      netPerKm: perKm,
      worth: _worth(task.payout, net, perKm),
    );
  }

  JobWorth? _worth(double payout, double net, double? perKm) {
    if (payout <= 0) return null;
    if (net <= 0) return JobWorth.low;
    if (perKm == null) return JobWorth.good; // no riding needed
    final benchmark = benchmarkNetPerKm;
    if (perKm >= benchmark) return JobWorth.good;
    if (perKm >= benchmark * okShare) return JobWorth.ok;
    return JobWorth.low;
  }

  // ---- Today's goal ------------------------------------------------------------

  double get todayNet => _sum(
        _done.where((t) => t.dueDate.calendarDaysFrom(_now) == 0),
        netOf,
      );

  /// 0–1 share of today's goal reached; 0 when there's no goal.
  double get goalProgress => profile.hasGoal
      ? (todayNet / profile.dailyGoal).clamp(0.0, 1.0).toDouble()
      : 0;

  bool get goalReached => profile.hasGoal && todayNet >= profile.dailyGoal;

  double get remainingToGoal =>
      profile.hasGoal ? (profile.dailyGoal - todayNet).clamp(0.0, double.infinity).toDouble() : 0;

  /// Average net per finished paid job; null when there's no history.
  double? get averageNetPerJob {
    final paid = _done.where((t) => t.payout > 0).toList();
    if (paid.isEmpty) return null;
    return _sum(paid, netOf) / paid.length;
  }

  /// Roughly how many average jobs are left to reach today's goal.
  int? get jobsToGoal {
    final average = averageNetPerJob;
    if (!profile.hasGoal || goalReached || average == null || average <= 0) {
      return null;
    }
    return (remainingToGoal / average).ceil();
  }

  // ---- Platforms -----------------------------------------------------------------

  /// Net ₹/km per platform, best first. Only platforms with distance data.
  List<(GigPlatform, double)> get netPerKmByPlatform {
    final groups = <GigPlatform, List<Task>>{};
    for (final task in _done) {
      groups.putIfAbsent(task.platform, () => []).add(task);
    }
    final result = <(GigPlatform, double)>[
      for (final MapEntry(key: platform, value: jobs) in groups.entries)
        if (_netPerKm(jobs) case final perKm?) (platform, perKm),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    return result;
  }

  /// Best vs worst platform by net ₹/km; null with fewer than two platforms.
  PlatformComparison? get platformComparison {
    final ranked = netPerKmByPlatform;
    if (ranked.length < 2) return null;
    return PlatformComparison(
      best: ranked.first.$1,
      bestNetPerKm: ranked.first.$2,
      worst: ranked.last.$1,
      worstNetPerKm: ranked.last.$2,
    );
  }

  // ---- Helpers ---------------------------------------------------------------

  double? _netPerKm(Iterable<Task> tasks) {
    final rides = tasks.where((t) => t.payout > 0 && t.distanceKm > 0).toList();
    final km = _sum(rides, (t) => t.distanceKm);
    if (km <= 0) return null;
    return _sum(rides, netOf) / km;
  }

  static double _sum(Iterable<Task> tasks, double Function(Task) value) =>
      tasks.fold(0, (total, t) => total + value(t));}

/// How the best-paying platform compares with the worst, per km.
class PlatformComparison extends Equatable {
  const PlatformComparison({
    required this.best,
    required this.bestNetPerKm,
    required this.worst,
    required this.worstNetPerKm,
  });

  final GigPlatform best;
  final double bestNetPerKm;
  final GigPlatform worst;
  final double worstNetPerKm;

  /// How much more the best platform pays per km, in percent; null when the
  /// worst one didn't cover fuel (no meaningful ratio).
  int? get percentMore => worstNetPerKm > 0
      ? ((bestNetPerKm / worstNetPerKm - 1) * 100).round()
      : null;

  @override
  List<Object?> get props => [best, bestNetPerKm, worst, worstNetPerKm];
}
