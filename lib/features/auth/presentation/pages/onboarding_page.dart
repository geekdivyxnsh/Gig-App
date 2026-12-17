import 'package:material_ui/material_ui.dart';

import 'package:gig_task_manager/core/theme/app_colors.dart';
import 'package:gig_task_manager/core/widgets/illustrations.dart';
import 'package:gig_task_manager/core/widgets/common_widgets.dart';
import 'package:gig_task_manager/features/auth/presentation/pages/login_page.dart';
import 'package:gig_task_manager/features/auth/presentation/pages/register_page.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  static Route<void> route() =>
      MaterialPageRoute<void>(builder: (_) => const OnboardingPage());

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final blob = size.shortestSide * 1.1;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Soft decorative circles, echoing the reference design.
          Positioned(
            left: -blob * 0.45,
            bottom: -blob * 0.55,
            child: _Blob(size: blob, alpha: 0.18),
          ),
          Positioned(
            right: -blob * 0.25,
            bottom: -blob * 0.3,
            child: _Blob(size: blob * 0.55, alpha: 0.9),
          ),
          SafeArea(
            child: MaxWidthBox(
              maxWidth: 420,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  children: [
                    const Spacer(flex: 3),
                    const _HeroArt(),
                    const SizedBox(height: 28),
                    Text(
                      'Every gig, one app.',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Plan Blinkit, Zepto and other delivery jobs, find the '
                      'nearest ones, and track your payouts and ratings.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const _FeatureHighlight(),
                    const Spacer(flex: 2),
                    FilledButton(
                      onPressed: () =>
                          Navigator.of(context).push(RegisterPage.route()),
                      child: const Text('Get started'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () =>
                          Navigator.of(context).push(LoginPage.route()),
                      child: const Text('I already have an account'),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Introduces the Real Earnings feature on the start screen.
class _FeatureHighlight extends StatelessWidget {
  const _FeatureHighlight();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: AppColors.headerGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.savings_rounded,
                color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'NEW',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Real Earnings',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                const Text(
                  'See what you keep after fuel, which jobs are worth it, '
                  'and how close you are to your daily goal.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                    height: 1.35,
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

/// Scooter illustration on a blue gradient disc.
class _HeroArt extends StatelessWidget {
  const _HeroArt();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 230,
      height: 230,
      decoration: BoxDecoration(
        gradient: AppColors.headerGradient,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: const Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(child: ClipOval(child: HeaderBubbles())),
          Padding(
            padding: EdgeInsets.only(top: 18),
            child: DeliveryRiderIllustration(width: 170),
          ),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.alpha});

  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primaryLight.withValues(alpha: alpha * 0.35),
        shape: BoxShape.circle,
      ),
    );
  }
}
