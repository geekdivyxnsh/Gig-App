import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gig_task_manager/core/theme/app_colors.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/gig_platform.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_filter.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task_priority.dart';
import 'package:gig_task_manager/features/tasks/presentation/bloc/task_list_bloc.dart';
import 'package:gig_task_manager/features/tasks/presentation/utils/task_ui.dart';

/// Horizontal row of status, sort, platform and priority filters.
class TaskFilterBar extends StatelessWidget {
  const TaskFilterBar({super.key});

  static const _statuses = [
    (TaskStatusFilter.incomplete, 'To do', Icons.radio_button_unchecked_rounded),
    (TaskStatusFilter.completed, 'Done', Icons.check_circle_rounded),
    (TaskStatusFilter.all, 'All', Icons.list_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocSelector<TaskListBloc, TaskListState, TaskFilter>(
      selector: (state) => state.filter,
      builder: (context, filter) {
        final bloc = context.read<TaskListBloc>();
        void update(TaskFilter f) => bloc.add(TaskListFilterChanged(f));

        return SizedBox(
          height: 58,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
            children: [
              for (final (status, label, icon) in _statuses)
                _FilterPill(
                  label: label,
                  icon: icon,
                  selected: filter.status == status,
                  onTap: () => update(filter.copyWith(status: status)),
                ),
              const _Divider(),
              _FilterPill(
                label: 'Nearest first',
                icon: Icons.near_me_rounded,
                selected: filter.nearestFirst,
                onTap: () =>
                    update(filter.copyWith(nearestFirst: !filter.nearestFirst)),
              ),
              const _Divider(),
              for (final platform in GigPlatform.values)
                _FilterPill(
                  label: platform.label,
                  icon: platform.icon,
                  iconColor: platform.color,
                  selected: filter.platforms.contains(platform),
                  onTap: () {
                    final next = {...filter.platforms};
                    if (!next.remove(platform)) next.add(platform);
                    update(filter.copyWith(platforms: next));
                  },
                ),
              const _Divider(),
              for (final priority in TaskPriority.values.reversed)
                _FilterPill(
                  label: priority.label,
                  dotColor: priority.color,
                  selected: filter.priorities.contains(priority),
                  onTap: () {
                    final next = {...filter.priorities};
                    if (!next.remove(priority)) next.add(priority);
                    update(filter.copyWith(priorities: next));
                  },
                ),
              if (filter.hasActiveFilters)
                TextButton.icon(
                  onPressed: () => update(filter.cleared()),
                  icon: const Icon(Icons.close_rounded, size: 16),
                  label: const Text('Clear'),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    textStyle: const TextStyle(fontSize: 12.5),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.dotColor,
    this.icon,
    this.iconColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? dotColor;
  final IconData? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? Colors.white : AppColors.textPrimary;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? AppColors.primary : AppColors.surface,
          shape: StadiumBorder(
            side: BorderSide(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(
                      icon,
                      size: 15,
                      color: selected
                          ? Colors.white
                          : iconColor ?? AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                  ] else if (dotColor != null) ...[
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: selected ? Colors.white : dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      color: foreground,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(right: 8),
      child: VerticalDivider(
        width: 1,
        thickness: 1,
        indent: 6,
        endIndent: 6,
        color: AppColors.border,
      ),
    );
  }
}
