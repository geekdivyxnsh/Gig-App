import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gig_task_manager/core/theme/app_colors.dart';
import 'package:gig_task_manager/core/utils/date_x.dart';
import 'package:gig_task_manager/core/widgets/illustrations.dart';
import 'package:gig_task_manager/features/auth/domain/entities/app_user.dart';
import 'package:gig_task_manager/features/earnings/domain/entities/earnings_report.dart';
import 'package:gig_task_manager/features/earnings/presentation/cubit/earnings_profile_cubit.dart';
import 'package:gig_task_manager/features/earnings/presentation/widgets/real_earnings_widgets.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/gig_stats.dart';
import 'package:gig_task_manager/features/tasks/presentation/bloc/task_list_bloc.dart';
import 'package:gig_task_manager/features/tasks/presentation/utils/task_ui.dart';
import 'package:gig_task_manager/features/tasks/presentation/widgets/charts.dart';
import 'package:gig_task_manager/features/tasks/presentation/widgets/gig_widgets.dart';

/// Earnings overview: totals, last 7 days, per-platform split, recent payouts.
class PayoutsTab extends StatelessWidget {
  const PayoutsTab({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskListBloc, TaskListState>(
      builder: (context, state) {
        final now = DateTime.now();
        final stats = GigStats(state.tasks, now: now);
        final earnings = EarningsReport(
          state.tasks,
          profile: context.watch<EarningsProfileCubit>().state.profile,
          now: now,
        );
        final byPlatform = stats.earnedByPlatform;
        final recent = (stats.done.where((t) => t.payout > 0).toList()
              ..sort((a, b) => b.dueDate.compareTo(a.dueDate)))
            .take(8)
            .toList();

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: GradientHeader(
                user: user,
                eyebrow: 'Total earned',
                title: GigFormat.rupees(stats.earned),
                illustration: const HeaderIconArt(
                  icon: Icons.account_balance_wallet_rounded,
                ),
                bottom: HeaderStatRow(
                  children: [
                    HeaderStat(
                      icon: Icons.today_rounded,
                      value: GigFormat.rupees(stats.todayEarned),
                      label: 'Today',
                    ),
                    HeaderStat(
                      icon: Icons.date_range_rounded,
                      value: GigFormat.rupees(stats.thisWeekEarned),
                      label: 'Last 7 days',
                    ),
                    HeaderStat(
                      icon: Icons.hourglass_top_rounded,
                      value: GigFormat.rupees(stats.pendingPayout),
                      label: 'Pending',
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: contentPadding(context, top: 18, bottom: 32),
              sliver: SliverList.list(
                children: [
                  RealEarningsCard(report: earnings),
                  GigCard(
                    title: 'This week',
                    trailing: Text(
                      GigFormat.rupees(stats.thisWeekEarned),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    child: WeeklyBarChart(
                      values: stats.lastSevenDays,
                      today: now,
                    ),
                  ),
                  GigCard(
                    title: 'By platform',
                    child: byPlatform.isEmpty
                        ? const _Hint(
                            'Finish a job with a payout to see your split '
                            'across Blinkit, Zepto and others.',
                          )
                        : Column(
                            children: [
                              for (final (platform, amount) in byPlatform)
                                ShareBar(
                                  leading: PlatformAvatar(
                                    platform: platform,
                                    size: 36,
                                  ),
                                  label: platform.label,
                                  valueText: GigFormat.rupees(amount),
                                  fraction: amount / stats.earned,
                                  color: platform.color,
                                ),
                            ],
                          ),
                  ),
                  GigCard(
                    title: 'Recent payouts',
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                    child: recent.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.only(bottom: 10),
                            child: _Hint('No payouts yet.'),
                          )
                        : Column(
                            children: [
                              for (final task in recent)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Row(
                                    children: [
                                      PlatformAvatar(platform: task.platform),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              task.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w500,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            Text(
                                              '${task.platform.label} · '
                                              '${DateFormats.friendly(task.dueDate, now: now)}',
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        '+${GigFormat.rupees(task.payout)}',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.success,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
    );
  }
}
