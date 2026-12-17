import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:gig_task_manager/core/theme/app_colors.dart';

/// A delivery rider on a scooter, drawn in code so it scales cleanly and
/// needs no image assets.
class DeliveryRiderIllustration extends StatelessWidget {
  const DeliveryRiderIllustration({
    super.key,
    this.width = 170,
    this.onDark = true,
  });

  final double width;

  /// White scooter for blue backgrounds; blue scooter for white ones.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: width * 0.72,
        child: CustomPaint(
          painter: _RiderPainter(
            body: onDark ? Colors.white : AppColors.primary,
            detail: onDark ? AppColors.primaryDark : AppColors.textPrimary,
            shirt: onDark ? const Color(0xFFB9CCFF) : AppColors.primaryLight,
            speedLines: onDark
                ? Colors.white.withValues(alpha: 0.55)
                : AppColors.primaryLight.withValues(alpha: 0.6),
          ),
        ),
      ),
    );
  }
}

class _RiderPainter extends CustomPainter {
  const _RiderPainter({
    required this.body,
    required this.detail,
    required this.shirt,
    required this.speedLines,
  });

  final Color body;
  final Color detail;
  final Color shirt;
  final Color speedLines;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    Offset p(double x, double y) => Offset(x * w, y * h);
    Paint fill(Color c) => Paint()..color = c;
    Paint stroke(Color c, double width) => Paint()
      ..color = c
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Ground shadow.
    canvas.drawOval(
      Rect.fromCenter(center: p(0.54, 0.95), width: w * 0.78, height: h * 0.06),
      fill(detail.withValues(alpha: 0.18)),
    );

    // Speed lines.
    final lines = stroke(speedLines, h * 0.028);
    canvas
      ..drawLine(p(0.0, 0.52), p(0.1, 0.52), lines)
      ..drawLine(p(0.02, 0.64), p(0.08, 0.64), lines)
      ..drawLine(p(0.0, 0.76), p(0.07, 0.76), lines);

    // Wheels.
    for (final c in [p(0.3, 0.82), p(0.8, 0.82)]) {
      canvas
        ..drawCircle(c, h * 0.12, fill(detail))
        ..drawCircle(c, h * 0.05, fill(body));
    }

    // Delivery box on the back.
    final box = RRect.fromRectAndRadius(
      Rect.fromLTWH(0.12 * w, 0.28 * h, 0.27 * w, 0.32 * h),
      Radius.circular(h * 0.05),
    );
    canvas
      ..drawRRect(box, fill(AppColors.accentGold))
      ..drawRect(
        Rect.fromLTWH(0.12 * w, 0.4 * h, 0.27 * w, 0.06 * h),
        fill(AppColors.accentOrange),
      );

    // Rider: leg, torso, arm.
    canvas
      ..drawLine(p(0.5, 0.58), p(0.66, 0.7), stroke(detail, h * 0.09))
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0.43 * w, 0.3 * h, 0.15 * w, 0.32 * h),
          Radius.circular(w * 0.06),
        ),
        fill(shirt),
      )
      ..drawLine(p(0.54, 0.4), p(0.76, 0.33), stroke(shirt, h * 0.075));

    // Scooter body.
    final scooter = Path()
      ..moveTo(0.18 * w, 0.8 * h)
      ..lineTo(0.62 * w, 0.8 * h)
      ..quadraticBezierTo(0.7 * w, 0.64 * h, 0.82 * w, 0.68 * h)
      ..lineTo(0.92 * w, 0.76 * h)
      ..lineTo(0.86 * w, 0.48 * h)
      ..lineTo(0.79 * w, 0.48 * h)
      ..lineTo(0.72 * w, 0.66 * h)
      ..lineTo(0.42 * w, 0.66 * h)
      ..quadraticBezierTo(0.22 * w, 0.62 * h, 0.18 * w, 0.8 * h)
      ..close();
    canvas.drawPath(scooter, fill(body));

    // Handlebar and headlight.
    final bar = stroke(detail, h * 0.035);
    canvas
      ..drawLine(p(0.83, 0.5), p(0.78, 0.31), bar)
      ..drawLine(p(0.74, 0.31), p(0.83, 0.31), bar)
      ..drawCircle(p(0.89, 0.55), h * 0.035, fill(AppColors.accentGold));

    // Head with helmet.
    final head = p(0.52, 0.19);
    final r = h * 0.11;
    canvas
      ..drawCircle(head, r, fill(AppColors.skin))
      ..drawArc(
        Rect.fromCircle(center: head, radius: r * 1.12),
        math.pi,
        math.pi,
        true,
        fill(AppColors.accentOrange),
      )
      ..drawLine(
        head.translate(-r * 1.1, 0),
        head.translate(r * 1.25, 0),
        stroke(AppColors.accentOrange, h * 0.03),
      );
  }

  @override
  bool shouldRepaint(_RiderPainter old) =>
      old.body != body || old.detail != detail || old.shirt != shirt;
}

/// Icon on layered soft circles with floating dots, for empty states and
/// section art.
class SpotIllustration extends StatelessWidget {
  const SpotIllustration({
    super.key,
    required this.icon,
    this.size = 150,
    this.color = AppColors.primary,
  });

  final IconData icon;
  final double size;
  final Color color;

  static const _dots = <(Alignment, Color, double)>[
    (Alignment(-0.9, -0.55), AppColors.accentGold, 0.06),
    (Alignment(0.85, -0.8), AppColors.primaryLight, 0.05),
    (Alignment(0.95, 0.35), AppColors.accentOrange, 0.07),
    (Alignment(-0.75, 0.8), AppColors.primaryLight, 0.045),
    (Alignment(0.15, -1.0), AppColors.border, 0.05),
  ];

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: size * 0.92,
              height: size * 0.92,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
            Container(
              width: size * 0.66,
              height: size * 0.66,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
            ),
            for (final (alignment, dotColor, scale) in _dots)
              Align(
                alignment: alignment,
                child: Container(
                  width: size * scale,
                  height: size * scale,
                  decoration:
                      BoxDecoration(color: dotColor, shape: BoxShape.circle),
                ),
              ),
            Container(
              width: size * 0.4,
              height: size * 0.4,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color.lerp(color, Colors.white, 0.25)!, color],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(size * 0.12),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: size * 0.22),
            ),
          ],
        ),
      ),
    );
  }
}

/// White icon tile with orbiting dots, for the right side of blue headers.
class HeaderIconArt extends StatelessWidget {
  const HeaderIconArt({super.key, required this.icon, this.size = 96});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: size * 0.9,
              height: size * 0.9,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
            ),
            const Align(
              alignment: Alignment(0.9, -0.85),
              child: _Dot(color: AppColors.accentGold, size: 10),
            ),
            const Align(
              alignment: Alignment(-0.95, 0.5),
              child: _Dot(color: Colors.white, size: 7),
            ),
            const Align(
              alignment: Alignment(0.75, 0.9),
              child: _Dot(color: AppColors.accentOrange, size: 8),
            ),
            Transform.rotate(
              angle: -0.12,
              child: Container(
                width: size * 0.52,
                height: size * 0.52,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(size * 0.16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryDark.withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(icon, color: AppColors.primary, size: size * 0.28),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

/// Faint circles layered on blue headers.
class HeaderBubbles extends StatelessWidget {
  const HeaderBubbles({super.key});

  @override
  Widget build(BuildContext context) {
    Widget circle(double size, double alpha) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: alpha),
            shape: BoxShape.circle,
          ),
        );
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(right: -50, top: -60, child: circle(190, 0.08)),
          Positioned(left: -60, bottom: -90, child: circle(170, 0.07)),
          Positioned(right: 90, bottom: -30, child: circle(60, 0.06)),
        ],
      ),
    );
  }
}
