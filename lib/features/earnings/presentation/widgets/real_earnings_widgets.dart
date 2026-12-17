import 'package:material_ui/material_ui.dart';

import 'package:gig_task_manager/core/theme/app_colors.dart';
import 'package:gig_task_manager/features/earnings/domain/entities/earnings_profile.dart';
import 'package:gig_task_manager/features/earnings/domain/entities/earnings_report.dart';
import 'package:gig_task_manager/features/earnings/presentation/widgets/earnings_setup_sheet.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/gig_platform.dart';
import 'package:gig_task_manager/features/tasks/presentation/utils/task_ui.dart';
import 'package:gig_task_manager/features/tasks/presentation/widgets/gig_widgets.dart';

// ---- Labels -----------------------------------------------------------------

extension VehicleTypeUi on VehicleType {
  String get label => switch (this) {
        VehicleType.petrolBike => 'Petrol bike',
        VehicleType.electric => 'Electric',
        VehicleType.bicycle => 'Bicycle',
      };

  IconData get icon => switch (this) {
        VehicleType.petrolBike => Icons.two_wheeler_rounded,
        VehicleType.electric => Icons.electric_moped_rounded,
        VehicleType.bicycle => Icons.pedal_bike_rounded,
      };
}

extension JobWorthUi on JobWorth {
  String get label => switch (this) {
        JobWorth.good => 'Good',
        JobWorth.ok => 'OK',
        JobWorth.low => 'Low',
      };

  Color get color => switch (this) {
        JobWorth.good => AppColors.success,
        JobWorth.ok => AppColors.warning,
        JobWorth.low => AppColors.danger,
      };
}

abstract final class EarningsFormat {
  /// Whole rupees, e.g. "₹59".
  static String rupees(double amount) =>
      GigFormat.rupees(amount.roundToDouble());

  /// "₹24/km", or "₹2.5/km" for small amounts with paise.
  static String perKm(double amount) {
    final text = amount.abs() < 10 && amount != amount.roundToDouble()
        ? amount.toStringAsFixed(1)
        : amount.round().toString();
    return '₹$text/km';
  }

  static String _name(GigPlatform p) =>
      p == GigPlatform.other ? 'Other jobs' : p.label;

  /// Sentence comparing platforms, or null when there's nothing to say.
  static String? platformTip(PlatformComparison? c) {
    if (c == null) return null;
    final more = c.percentMore;
    if (more == null) {
      return '${_name(c.best)} paid you best per km. '
          '${_name(c.worst)} barely covered your fuel.';
    }
    if (more < 10) return 'Your platforms pay about the same per km.';
    return '${_name(c.best)} paid you $more% more per km '
        'than ${_name(c.worst)}.';
  }
}

// ---- Worth-it badge -----------------------------------------------------------

/// Small "● Good · ₹24/km" pill shown on upcoming jobs.
class WorthBadge extends StatelessWidget {
  const WorthBadge({super.key, required this.worth, this.netPerKm});

  final JobWorth worth;
  final double? netPerKm;

  @override
  Widget build(BuildContext context) {
    final text = netPerKm == null
        ? worth.label
        : '${worth.label} · ${EarningsFormat.perKm(netPerKm!)}';
    return Semantics(
      label: 'Worth it: $text',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: worth.color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration:
                  BoxDecoration(color: worth.color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 4),
            Text(
              text,
              style: TextStyle(
                color: worth.color,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---- Daily goal card (My tasks) -------------------------------------------------

/// Today's net earnings against the daily goal, or a prompt to set up.
class DailyGoalCard extends StatelessWidget {
  const DailyGoalCard({super.key, required this.report});

  final EarningsReport report;

  @override
  Widget build(BuildContext context) {
    final profile = report.profile;
    if (!profile.isSetUp) return const _SetUpPrompt();

    final String hint;
    if (!profile.hasGoal) {
      hint = 'Set a daily goal to track your progress.';
    } else if (report.goalReached) {
      hint = 'Goal reached. Great riding today!';
    } else if (report.jobsToGoal case final jobs?) {
      hint = 'About $jobs more ${jobs == 1 ? 'job' : 'jobs'} like your '
          'average to reach it.';
    } else {
      hint = 'Finish paid jobs to see your progress.';
    }

    return _CardShell(
      onTap: () => showEarningsSetupSheet(context),
      child: Row(
        children: [
          _GoalRing(progress: report.goalProgress, reached: report.goalReached),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Today's net earnings",
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: EarningsFormat.rupees(report.todayNet),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (profile.hasGoal)
                        TextSpan(
                          text: '  of ${EarningsFormat.rupees(profile.dailyGoal)}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hint,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.tune_rounded, size: 20, color: AppColors.primary),
        ],
      ),
    );
  }
}

class _GoalRing extends StatelessWidget {
  const _GoalRing({required this.progress, required this.reached});

  final double progress;
  final bool reached;

  @override
  Widget build(BuildContext context) {
    final color = reached ? AppColors.success : AppColors.primary;
    return SizedBox.square(
      dimension: 58,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: progress),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) => Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: value,
              strokeWidth: 6,
              strokeCap: StrokeCap.round,
              backgroundColor: AppColors.primarySoft,
              color: color,
            ),
            Center(
              child: reached
                  ? Icon(Icons.check_rounded, color: color, size: 26)
                  : Text(
                      '${(value * 100).round()}%',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetUpPrompt extends StatelessWidget {
  const _SetUpPrompt();

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      onTap: () => showEarningsSetupSheet(context),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: AppColors.headerGradient,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.savings_rounded, color: Colors.white),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'See what you really earn',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Add your fuel cost and a daily goal to see net earnings '
                  'and which jobs are worth it.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: () => showEarningsSetupSheet(context),
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 38),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            child: const Text('Set up'),
          ),
        ],
      ),
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: child,
          ),
        ),
      ),
    );
  }
}

// ---- Payouts tab card -------------------------------------------------------------

/// Gross vs fuel vs net, net ₹/km per platform and a tip.
class RealEarningsCard extends StatelessWidget {
  const RealEarningsCard({super.key, required this.report});

  final EarningsReport report;

  @override
  Widget build(BuildContext context) {
    if (!report.profile.isSetUp) {
      return const Padding(
        padding: EdgeInsets.only(bottom: 14),
        child: _SetUpPrompt(),
      );
    }

    final byPlatform = report.netPerKmByPlatform;
    final tip = EarningsFormat.platformTip(report.platformComparison);
    final maxPerKm = byPlatform.isEmpty
        ? 1.0
        : byPlatform.map((e) => e.$2).reduce((a, b) => a > b ? a : b);

    return GigCard(
      title: 'Real earnings',
      trailing: TextButton.icon(
        onPressed: () => showEarningsSetupSheet(context),
        icon: const Icon(Icons.tune_rounded, size: 16),
        label: Text(
          '${report.profile.vehicle.label} · '
          '${EarningsFormat.perKm(report.profile.costPerKm)}',
        ),
        style: TextButton.styleFrom(
          visualDensity: VisualDensity.compact,
          textStyle: const TextStyle(fontSize: 12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _Figure(label: 'Gross', value: report.gross),
              const _Operator('−'),
              _Figure(
                label: 'Fuel',
                value: report.fuelCost,
                color: AppColors.danger,
              ),
              const _Operator('='),
              _Figure(
                label: 'You kept',
                value: report.net,
                color: AppColors.success,
                bold: true,
              ),
            ],
          ),
          if (report.averageNetPerKm case final perKm?) ...[
            const SizedBox(height: 10),
            Text(
              'On average you keep ₹${perKm.round()} for every km you ride.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          if (byPlatform.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text(
              'Net per km by platform',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            for (final (platform, perKm) in byPlatform)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 64,
                      child: Text(
                        platform.label,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: maxPerKm <= 0
                              ? 0
                              : (perKm / maxPerKm).clamp(0.0, 1.0).toDouble(),
                          minHeight: 8,
                          color: platform.color,
                          backgroundColor: AppColors.primarySoft,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 56,
                      child: Text(
                        EarningsFormat.perKm(perKm),
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
          if (tip != null) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lightbulb_rounded,
                      size: 18, color: AppColors.accentGold),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tip,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textPrimary,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({
    required this.label,
    required this.value,
    this.color = AppColors.textPrimary,
    this.bold = false,
  });

  final String label;
  final double value;
  final Color color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              EarningsFormat.rupees(value),
              style: TextStyle(
                fontSize: bold ? 17 : 15,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                color: color,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _Operator extends StatelessWidget {
  const _Operator(this.symbol);

  final String symbol;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Text(
        symbol,
        style: const TextStyle(fontSize: 16, color: AppColors.textSecondary),
      ),
    );
  }
}

// ---- Editor preview ------------------------------------------------------------------

/// Live "you'll keep" line under the payout and distance fields.
class NetPreview extends StatelessWidget {
  const NetPreview({super.key, required this.value});

  final JobValue value;

  @override
  Widget build(BuildContext context) {
    final worth = value.worth;
    if (worth == null) return const SizedBox.shrink();
    final fuel = value.fuelCost > 0
        ? ' after ${EarningsFormat.rupees(value.fuelCost)} fuel'
        : '';
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: worth.color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: worth.color.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(Icons.savings_outlined, size: 18, color: worth.color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              "You'll keep ${EarningsFormat.rupees(value.net)}$fuel",
              style: const TextStyle(fontSize: 12.5),
            ),
          ),
          WorthBadge(worth: worth, netPerKm: value.netPerKm),
        ],
      ),
    );
  }
}

