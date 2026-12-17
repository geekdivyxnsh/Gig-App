import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gig_task_manager/core/theme/app_colors.dart';
import 'package:gig_task_manager/core/utils/date_x.dart';
import 'package:gig_task_manager/core/widgets/common_widgets.dart';
import 'package:gig_task_manager/core/widgets/illustrations.dart';
import 'package:gig_task_manager/features/auth/domain/entities/app_user.dart';
import 'package:gig_task_manager/features/earnings/domain/entities/earnings_report.dart';
import 'package:gig_task_manager/features/earnings/presentation/cubit/earnings_profile_cubit.dart';
import 'package:gig_task_manager/features/earnings/presentation/widgets/real_earnings_widgets.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/gig_stats.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_filter.dart';
import 'package:gig_task_manager/features/tasks/presentation/bloc/task_list_bloc.dart';
import 'package:gig_task_manager/features/tasks/presentation/pages/home_page.dart';
import 'package:gig_task_manager/features/tasks/presentation/utils/task_ui.dart';
import 'package:gig_task_manager/features/tasks/presentation/utils/sample_jobs.dart';
import 'package:gig_task_manager/features/tasks/presentation/widgets/gig_widgets.dart';
import 'package:gig_task_manager/features/tasks/presentation/widgets/task_filter_bar.dart';
import 'package:gig_task_manager/features/tasks/presentation/widgets/task_tile.dart';

/// Jobs still to do, grouped by day or sorted by distance.
class UpcomingTab extends StatelessWidget {
  const UpcomingTab({super.key, required this.user});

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

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: GradientHeader(
                user: user,
                eyebrow: 'Hi ${user.shortName} · ${DateFormats.longDay(now)}',
                title: 'My tasks',
                top: const _SearchField(),
                illustration: const DeliveryRiderIllustration(width: 128),
                bottom: HeaderStatRow(
                  children: [
                    HeaderStat(
                      icon: Icons.work_history_rounded,
                      value: '${stats.upcoming.length}',
                      label: stats.todayCount > 0
                          ? '${stats.todayCount} due today'
                          : 'Upcoming jobs',
                    ),
                    HeaderStat(
                      icon: Icons.currency_rupee_rounded,
                      value: GigFormat.rupees(stats.pendingPayout),
                      label: 'To earn',
                    ),
                    stats.overdueCount > 0
                        ? HeaderStat(
                            icon: Icons.warning_amber_rounded,
                            value: '${stats.overdueCount}',
                            label: 'Overdue',
                            highlight: true,
                          )
                        : HeaderStat(
                            icon: Icons.route_rounded,
                            value: stats.upcomingKm > 0
                                ? GigFormat.distance(stats.upcomingKm)
                                : '0 km',
                            label: 'To ride',
                          ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: contentPadding(context, top: 16),
              sliver: SliverToBoxAdapter(
                child: DailyGoalCard(report: earnings),
              ),
            ),
            const SliverToBoxAdapter(
              child: MaxWidthBox(maxWidth: 760, child: TaskFilterBar()),
            ),
            ..._body(context, state, earnings, now),
          ],
        );
      },
    );
  }

  List<Widget> _body(
    BuildContext context,
    TaskListState state,
    EarningsReport earnings,
    DateTime now,
  ) {
    final bloc = context.read<TaskListBloc>();

    Widget fill(Widget child) => SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: child),
        );

    if (state.tasks.isEmpty) {
      switch (state.status) {
        case TaskListStatus.initial:
        case TaskListStatus.loading:
          return [fill(const CircularProgressIndicator())];
        case TaskListStatus.failure:
          return [
            fill(
              GigEmptyState(
                icon: Icons.cloud_off_rounded,
                title: "Couldn't load your jobs",
                message: state.errorMessage ?? 'Please try again.',
                actionLabel: 'Retry',
                onAction: () =>
                    bloc.add(const TaskListSubscriptionRequested()),
              ),
            ),
          ];
        case TaskListStatus.success:
          break;
      }
    }

    if (state.tasks.isEmpty) {
      return [
        fill(
          GigEmptyState(
            icon: Icons.delivery_dining_rounded,
            title: 'No jobs yet',
            message: 'Add your next Blinkit, Zepto or other gig with the '
                'button below, or load some examples to look around.',
            actionLabel: 'Add sample jobs',
            onAction: () => bloc.add(
              TaskListSampleJobsRequested(buildSampleJobs(DateTime.now())),
            ),
          ),
        ),
      ];
    }

    // Status, priority, platform and search filters; sorted by due date.
    final visible = state.filter.apply(state.tasks);
    if (visible.isEmpty) {
      final allDone = state.filter.status == TaskStatusFilter.incomplete &&
          !state.filter.hasActiveFilters &&
          state.filter.query.trim().isEmpty;
      return [
        fill(
          GigEmptyState(
            icon: allDone
                ? Icons.celebration_rounded
                : Icons.filter_alt_off_rounded,
            title: allDone ? 'All caught up!' : 'No matching jobs',
            message: allDone
                ? 'Every job is done. Add a new one with the button below.'
                : 'Try a different filter or search.',
            actionLabel: state.filter.hasActiveFilters ? 'Clear filters' : null,
            onAction: () =>
                bloc.add(TaskListFilterChanged(state.filter.cleared())),
          ),
        ),
      ];
    }

    final List<Widget> rows;
    if (state.filter.nearestFirst) {
      rows = [
        SectionTitle('Nearest first', count: visible.length),
        for (final task in visible) _tile(context, task, earnings),
      ];
    } else {
      rows = [
        for (final item in buildSectionedItems(visible, now))
          switch (item) {
            SectionHeaderItem(:final section, :final count) =>
              SectionTitle(section.label, count: count),
            TaskItem(:final task) => _tile(context, task, earnings),
          },
      ];
    }

    return [
      SliverPadding(
        padding: contentPadding(context, bottom: 100),
        sliver: SliverList.list(children: rows),
      ),
    ];
  }

  Widget _tile(BuildContext context, Task task, EarningsReport earnings) {
    final bloc = context.read<TaskListBloc>();
    return TaskTile(
      task: task,
      onToggle: () => bloc.add(TaskListCompletionToggled(task)),
      onTap: () => openTaskEditor(context, task: task),
      onDelete: () {
        bloc.add(TaskListTaskDeleted(task));
        showDeletedSnack(context);
      },
      onRate: (rating) => bloc.add(TaskListRatingChanged(task, rating)),
      value: earnings.profile.isSetUp ? earnings.valueOf(task) : null,
    );
  }
}

class _SearchField extends StatefulWidget {
  const _SearchField();

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {}); // toggles the clear button
    context.read<TaskListBloc>().add(TaskListSearchChanged(value));
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(22),
      borderSide: BorderSide.none,
    );
    return SizedBox(
      height: 44,
      child: TextField(
        controller: _controller,
        onChanged: _onChanged,
        textInputAction: TextInputAction.search,
        style: const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Search jobs',
          fillColor: Colors.white,
          contentPadding: EdgeInsets.zero,
          prefixIcon: const Icon(Icons.search_rounded,
              color: AppColors.textSecondary, size: 20),
          suffixIcon: _controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () {
                    _controller.clear();
                    _onChanged('');
                  },
                ),
          border: border,
          enabledBorder: border,
          focusedBorder: border,
        ),
      ),
    );
  }
}
