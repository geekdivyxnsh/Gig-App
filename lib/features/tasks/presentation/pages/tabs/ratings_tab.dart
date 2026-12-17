import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gig_task_manager/core/theme/app_colors.dart';
import 'package:gig_task_manager/core/utils/date_x.dart';
import 'package:gig_task_manager/core/widgets/illustrations.dart';
import 'package:gig_task_manager/features/auth/domain/entities/app_user.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/gig_stats.dart';
import 'package:gig_task_manager/features/tasks/presentation/bloc/task_list_bloc.dart';
import 'package:gig_task_manager/features/tasks/presentation/utils/task_ui.dart';
import 'package:gig_task_manager/features/tasks/presentation/widgets/charts.dart';
import 'package:gig_task_manager/features/tasks/presentation/widgets/gig_widgets.dart';

/// How finished jobs went: average, star distribution, per-platform
/// averages, and jobs still waiting for a rating.
class RatingsTab extends StatelessWidget {
  const RatingsTab({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskListBloc, TaskListState>(
      buildWhen: (p, c) => p.tasks != c.tasks,
      builder: (context, state) {
        final now = DateTime.now();
        final stats = GigStats(state.tasks, now: now);
        final rated = stats.rated;
        final distribution = stats.ratingDistribution;
        final maxCount = distribution.fold<int>(0, (a, b) => a > b ? a : b);
        final bloc = context.read<TaskListBloc>();

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: GradientHeader(
                user: user,
                eyebrow: 'Your average rating',
                title: rated.isEmpty
                    ? 'No ratings yet'
                    : '${stats.averageRating.toStringAsFixed(1)} / 5',
                illustration: const HeaderIconArt(icon: Icons.star_rounded),
                bottom: HeaderStatRow(
                  children: [
                    HeaderStat(
                      icon: Icons.reviews_outlined,
                      value: '${rated.length}',
                      label: 'Rated jobs',
                    ),
                    HeaderStat(
                      icon: Icons.star_rounded,
                      value: '${distribution[4]}',
                      label: '5-star jobs',
                    ),
                    HeaderStat(
                      icon: Icons.rate_review_outlined,
                      value: '${stats.unrated.length}',
                      label: 'To rate',
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: contentPadding(context, top: 18, bottom: 32),
              sliver: SliverList.list(
                children: [
                  if (stats.unrated.isNotEmpty)
                    GigCard(
                      title: 'How did these jobs go?',
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                      child: Column(
                        children: [
                          for (final task in stats.unrated.take(6))
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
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
                                          DateFormats.friendly(task.dueDate,
                                              now: now),
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  StarRating(
                                    rating: 0,
                                    size: 22,
                                    onChanged: (r) => bloc.add(
                                      TaskListRatingChanged(task, r),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (rated.isEmpty && stats.unrated.isEmpty)
                    const GigEmptyState(
                      icon: Icons.star_rounded,
                      title: 'Ratings show up here',
                      message: 'Finish a job, then rate it from the Done tab '
                          'or here to track how your gigs go.',
                    ),
                  if (rated.isNotEmpty) ...[
                    GigCard(
                      title: 'Star breakdown',
                      trailing: StarRating(
                        rating: stats.averageRating,
                        size: 16,
                      ),
                      child: Column(
                        children: [
                          for (var stars = 5; stars >= 1; stars--)
                            ShareBar(
                              leading: SizedBox(
                                width: 34,
                                child: Row(
                                  children: [
                                    Text(
                                      '$stars',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const Icon(Icons.star_rounded,
                                        size: 16, color: AppColors.star),
                                  ],
                                ),
                              ),
                              label: _starLabel(stars),
                              valueText: '${distribution[stars - 1]}',
                              fraction: maxCount == 0
                                  ? 0
                                  : distribution[stars - 1] / maxCount,
                              color: AppColors.star,
                            ),
                        ],
                      ),
                    ),
                    GigCard(
                      title: 'By platform',
                      child: Column(
                        children: [
                          for (final (platform, average, count)
                              in stats.ratingByPlatform)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                children: [
                                  PlatformAvatar(platform: platform, size: 38),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          platform.label,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          '$count job${count == 1 ? '' : 's'}',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  StarRating(rating: average, size: 16),
                                  const SizedBox(width: 8),
                                  Text(
                                    average.toStringAsFixed(1),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  static String _starLabel(int stars) => switch (stars) {
        5 => 'Excellent',
        4 => 'Good',
        3 => 'Okay',
        2 => 'Poor',
        _ => 'Bad',
      };
}
