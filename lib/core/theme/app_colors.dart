import 'package:material_ui/material_ui.dart';

/// Blue-and-white palette.
abstract final class AppColors {
  static const primary = Color(0xFF1F5EFF);
  static const primaryLight = Color(0xFF5B8CFF);
  static const primaryDark = Color(0xFF0B3BB5);

  /// Very light blue used for soft fills behind icons and illustrations.
  static const primarySoft = Color(0xFFE8EFFF);

  static const background = Color(0xFFF4F7FE);
  static const surface = Colors.white;
  static const inputFill = Color(0xFFF0F4FC);
  static const border = Color(0xFFE2E8F4);

  static const textPrimary = Color(0xFF14213D);
  static const textSecondary = Color(0xFF7A869F);

  static const danger = Color(0xFFE5484D);
  static const warning = Color(0xFFF59E0B);
  static const success = Color(0xFF16A34A);
  static const star = Color(0xFFFFB400);

  // Illustration accents.
  static const accentOrange = Color(0xFFFF9F43);
  static const accentGold = Color(0xFFFFC542);
  static const skin = Color(0xFFFFD2B0);

  static const headerGradient = LinearGradient(
    colors: [primaryLight, primary, primaryDark],
    stops: [0, 0.55, 1],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
