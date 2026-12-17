import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gig_task_manager/core/utils/date_x.dart';
import 'package:gig_task_manager/core/widgets/illustrations.dart';
import 'package:gig_task_manager/features/auth/domain/entities/app_user.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/gig_stats.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task.dart';
import 'package:gig_task_manager/features/tasks/presentation/bloc/task_list_bloc.dart';
import 'package:gig_task_manager/features/tasks/presentation/pages/home_page.dart';
import 'package:gig_task_manager/features/tasks/presentation/utils/task_ui.dart';
import 'package:gig_task_manager/features/tasks/presentation/widgets/gig_widgets.dart';
import 'package:gig_task_manager/features/tasks/presentation/widgets/task_tile.dart';

/// Finished jobs, newest first, grouped by day. Tap the stars to rate.
class DoneTab extends StatelessWidget {
  const DoneTab({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskListBloc, TaskListState>(
      builder: (context, state) {
        final now = DateTime.now();
        final stats = GigStats(state.tasks, now: now);
        final done = [...stats.done]
          ..sort((a, b) => b.dueDate.compareTo(a.dueDate));

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: GradientHeader(
                user: user,
                eyebrow: 'Completed jobs',
                title: done.isEmpty
                    ? 'Nothing finished yet'
                    : 'Great work, ${user.shortName}!',
                illustration: const HeaderIconArt(icon: Icons.task_alt_rounded),
                bottom: HeaderStatRow(
                  children: [
                    HeaderStat(
                      icon: Icons.check_circle_outline_rounded,
                      value: '${done.length}',
                      label: 'Jobs done',
                    ),
                    HeaderStat(
                      icon: Icons.account_balance_wallet_outlined,
                      value: GigFormat.rupees(stats.earned),
                      label: 'Earned',
                    ),
                    HeaderStat(
                      icon: Icons.route_rounded,
                      value: stats.doneKm > 0
                          ? GigFormat.distance(stats.doneKm)
                          : '0 km',
                      label: 'Ridden',
                    ),
                  ],
                ),
              ),
            ),
            if (done.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: GigEmptyState(
                    icon: Icons.emoji_events_rounded,
                    title: 'No finished jobs yet',
                    message: 'Tick the circle on an upcoming job when you '
                        'finish it, and it will show up here.',
                  ),
                ),
              )
            else
              SliverPadding(
                padding: contentPadding(context, top: 4, bottom: 32),
                sliver: SliverList.list(
                  children: _rows(context, done, now),
                ),
              ),
          ],
        );
      },
    );
  }

  List<Widget> _rows(BuildContext context, List<Task> done, DateTime now) {
    final bloc = context.read<TaskListBloc>();
    final groups = <String, List<Task>>{};
    for (final task in done) {
      groups.putIfAbsent(_dayLabel(task.dueDate, now), () => []).add(task);
    }
    return [
      for (final MapEntry(key: label, value: tasks) in groups.entries) ...[
        SectionTitle(label, count: tasks.length),
        for (final task in tasks)
          TaskTile(
            task: task,
            onToggle: () => bloc.add(TaskListCompletionToggled(task)),
            onTap: () => openTaskEditor(context, task: task),
            onDelete: () {
              bloc.add(TaskListTaskDeleted(task));
              showDeletedSnack(context);
            },
            onRate: (rating) => bloc.add(TaskListRatingChanged(task, rating)),
          ),
      ],
    ];
  }

  static String _dayLabel(DateTime date, DateTime now) {
    final days = date.calendarDaysFrom(now);
    if (days == 0) return 'Today';
    if (days == -1) return 'Yesterday';
    if (date.year != now.year) return DateFormat('d MMM yyyy').format(date);
    return DateFormat('EEE, d MMM').format(date);
  }
}
