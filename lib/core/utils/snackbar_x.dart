import 'package:material_ui/material_ui.dart';

import 'package:gig_task_manager/core/theme/app_colors.dart';

extension SnackBarX on BuildContext {
  void showSnack(
    String message, {
    bool isError = false,
    SnackBarAction? action,
  }) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppColors.danger : AppColors.textPrimary,
          action: action,
        ),
      );
  }
}
