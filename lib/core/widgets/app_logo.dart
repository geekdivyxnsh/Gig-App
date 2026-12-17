import 'package:material_ui/material_ui.dart';

import 'package:gig_task_manager/core/theme/app_colors.dart';

/// Rounded check-mark logo with decorative confetti dots.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 88});

  final double size;

  static const _dots = <(Alignment, Color, double)>[
    (Alignment(-0.85, -0.35), AppColors.accentOrange, 0.09),
    (Alignment(-0.7, 0.2), AppColors.border, 0.07),
    (Alignment(-0.55, -0.85), AppColors.primaryLight, 0.06),
    (Alignment(0.8, -0.75), AppColors.accentGold, 0.07),
    (Alignment(0.9, -0.15), AppColors.textPrimary, 0.07),
    (Alignment(0.75, 0.45), AppColors.primaryLight, 0.09),
    (Alignment(0.05, 0.98), AppColors.primary, 0.05),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 1.9,
      height: size * 1.5,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (final (alignment, color, scale) in _dots)
            Align(
              alignment: alignment,
              child: Container(
                width: size * scale,
                height: size * scale,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ),
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(size * 0.22),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: size * 0.62,
            ),
          ),
        ],
      ),
    );
  }
}
