import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:gig_task_manager/core/theme/app_colors.dart';
import 'package:gig_task_manager/features/tasks/presentation/utils/task_ui.dart';

/// Earnings for the last 7 days as vertical bars (index 6 = today).
class WeeklyBarChart extends StatelessWidget {
  const WeeklyBarChart({super.key, required this.values, required this.today});

  final List<double> values;
  final DateTime today;

  static const _barArea = 110.0;

  @override
  Widget build(BuildContext context) {
    final maxValue = values.fold<double>(0, math.max);
    final day = DateTime(today.year, today.month, today.day);

    return Semantics(
      label: 'Earnings for the last 7 days',
      child: SizedBox(
        height: _barArea + 46,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < values.length; i++)
              Expanded(
                child: _Bar(
                  value: values[i],
                  fraction: maxValue == 0 ? 0 : values[i] / maxValue,
                  label: i == 6
                      ? 'Today'
                      : DateFormat.E()
                          .format(day.subtract(Duration(days: 6 - i))),
                  isToday: i == 6,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.value,
    required this.fraction,
    required this.label,
    required this.isToday,
  });

  final double value;
  final double fraction;
  final String label;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (value > 0)
          FittedBox(
            child: Text(
              GigFormat.rupeesShort(value),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isToday ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ),
        const SizedBox(height: 4),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: fraction),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
          builder: (context, f, _) => Container(
            width: 22,
            height: math.max(6, f * WeeklyBarChart._barArea),
            decoration: BoxDecoration(
              gradient: value > 0
                  ? LinearGradient(
                      colors: isToday
                          ? const [AppColors.primaryLight, AppColors.primaryDark]
                          : [
                              AppColors.primaryLight.withValues(alpha: 0.55),
                              AppColors.primary.withValues(alpha: 0.75),
                            ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    )
                  : null,
              color: value > 0 ? null : AppColors.border,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
            color: isToday ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Horizontal share bar: leading widget, label, value text and a filled track.
class ShareBar extends StatelessWidget {
  const ShareBar({
    super.key,
    required this.leading,
    required this.label,
    required this.valueText,
    required this.fraction,
    required this.color,
  });

  final Widget leading;
  final String label;
  final String valueText;
  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      valueText,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: fraction.clamp(0, 1)),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic,
                    builder: (context, f, _) => LinearProgressIndicator(
                      value: f,
                      minHeight: 8,
                      color: color,
                      backgroundColor: color.withValues(alpha: 0.12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
