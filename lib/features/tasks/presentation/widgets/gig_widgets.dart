import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gig_task_manager/core/theme/app_colors.dart';
import 'package:gig_task_manager/core/widgets/illustrations.dart';
import 'package:gig_task_manager/features/auth/domain/entities/app_user.dart';
import 'package:gig_task_manager/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:gig_task_manager/features/earnings/presentation/widgets/earnings_setup_sheet.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/gig_platform.dart';
import 'package:gig_task_manager/features/tasks/presentation/utils/task_ui.dart';

/// Side padding that keeps tab content at most [maxWidth] wide on tablets.
EdgeInsets contentPadding(
  BuildContext context, {
  double top = 0,
  double bottom = 24,
  double maxWidth = 720,
}) {
  final width = MediaQuery.sizeOf(context).width;
  final side = width > maxWidth + 40 ? (width - maxWidth) / 2 : 20.0;
  return EdgeInsets.fromLTRB(side, top, side, bottom);
}

/// Small coloured "Blinkit" / "Zepto" tag.
class PlatformBadge extends StatelessWidget {
  const PlatformBadge({super.key, required this.platform, this.dense = false});

  final GigPlatform platform;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 7 : 9,
        vertical: dense ? 2 : 3,
      ),
      decoration: BoxDecoration(
        color: platform.tint,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(platform.icon, size: dense ? 11 : 13, color: platform.color),
          const SizedBox(width: 4),
          Text(
            platform.label,
            style: TextStyle(
              color: platform.color,
              fontSize: dense ? 10.5 : 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Square icon tile in the platform colour, used at the start of rows.
class PlatformAvatar extends StatelessWidget {
  const PlatformAvatar({super.key, required this.platform, this.size = 42});

  final GigPlatform platform;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: platform.tint,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(platform.icon, color: platform.color, size: size * 0.5),
    );
  }
}

/// Row of 5 stars. Tappable when [onChanged] is given.
class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.rating,
    this.onChanged,
    this.size = 20,
  });

  final double rating;
  final ValueChanged<int>? onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    final interactive = onChanged != null;
    return Semantics(
      label: rating > 0
          ? 'Rated ${rating.toStringAsFixed(1)} out of 5'
          : 'Not rated',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            _star(i, interactive),
        ],
      ),
    );
  }

  Widget _star(int value, bool interactive) {
    final icon = rating >= value
        ? Icons.star_rounded
        : rating >= value - 0.5
            ? Icons.star_half_rounded
            : Icons.star_outline_rounded;
    final star = Icon(
      icon,
      size: size,
      color: rating >= value - 0.5 ? AppColors.star : AppColors.border,
    );
    if (!interactive) return star;
    return Semantics(
      button: true,
      label: 'Rate $value star${value == 1 ? '' : 's'}',
      excludeSemantics: true,
      child: InkResponse(
        onTap: () => onChanged!(value),
        radius: size,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          child: star,
        ),
      ),
    );
  }
}

/// Blue gradient header shared by all tabs.
class GradientHeader extends StatelessWidget {
  const GradientHeader({
    super.key,
    required this.user,
    required this.eyebrow,
    required this.title,
    this.illustration,
    this.top,
    this.bottom,
  });

  final AppUser user;

  /// Small line above the title (e.g. today's date).
  final String eyebrow;
  final String title;

  /// Graphic shown to the right of the title.
  final Widget? illustration;

  /// Optional row above the title, e.g. a search field.
  final Widget? top;

  /// Optional content under the title, e.g. stat cards.
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        child: Stack(
          children: [
            const Positioned.fill(child: HeaderBubbles()),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 16, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: top ?? const _Brand()),
                        const SizedBox(width: 8),
                        AccountButton(user: user),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                eyebrow,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: 12.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  height: 1.25,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (illustration != null) illustration!,
                      ],
                    ),
                    if (bottom != null) ...[
                      const SizedBox(height: 16),
                      bottom!,
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.delivery_dining_rounded,
              color: AppColors.primary, size: 22),
        ),
        const SizedBox(width: 10),
        const Text(
          'GigTasks',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

/// Glassy stat tile for the blue header.
class HeaderStat extends StatelessWidget {
  const HeaderStat({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.highlight = false,
  });

  final IconData icon;
  final String value;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: highlight
            ? AppColors.danger.withValues(alpha: 0.9)
            : Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.82),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

/// Row of [HeaderStat]s with equal widths.
class HeaderStatRow extends StatelessWidget {
  const HeaderStatRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(child: children[i]),
        ],
      ],
    );
  }
}

/// White rounded card with an optional title row.
class GigCard extends StatelessWidget {
  const GigCard({
    super.key,
    required this.child,
    this.title,
    this.trailing,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final String? title;
  final Widget? trailing;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    title!,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 14),
          ],
          child,
        ],
      ),
    );
  }
}

/// Illustrated empty state.
class GigEmptyState extends StatelessWidget {
  const GigEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SpotIllustration(icon: icon),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 12),
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

class AccountButton extends StatelessWidget {
  const AccountButton({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final initial = user.shortName.isEmpty ? '?' : user.shortName[0];
    return PopupMenuButton<String>(
      tooltip: 'Account',
      offset: const Offset(0, 52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (value) {
        switch (value) {
          case 'earnings':
            showEarningsSetupSheet(context);
          case 'logout':
            context.read<AuthBloc>().add(const AuthSignOutRequested());
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Text(
            user.email,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const PopupMenuItem<String>(
          value: 'earnings',
          child: Row(
            children: [
              Icon(Icons.savings_outlined, size: 18, color: AppColors.primary),
              SizedBox(width: 10),
              Text('Real Earnings settings'),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout_rounded, size: 18, color: AppColors.danger),
              SizedBox(width: 10),
              Text('Log out'),
            ],
          ),
        ),
      ],
      child: CircleAvatar(
        radius: 21,
        backgroundColor: Colors.white,
        child: Text(
          initial.toUpperCase(),
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}

/// Bold section title used above lists.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.count});

  final String title;
  final int? count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 10),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          if (count != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
