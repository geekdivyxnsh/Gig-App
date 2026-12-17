import 'package:gig_task_manager/core/error/failures.dart';
import 'package:gig_task_manager/features/tasks/domain/entities/task.dart';

/// Business rules every saved task must satisfy.
abstract final class TaskValidation {
  static const maxTitleLength = 80;
  static const maxDescriptionLength = 500;
  static const maxPayout = 100000.0;
  static const maxDistanceKm = 500.0;

  static ValidationFailure? validate(Task task) {
    final title = task.title.trim();
    if (title.isEmpty) return const ValidationFailure('Title is required');
    if (title.length > maxTitleLength) {
      return const ValidationFailure(
        'Title must be $maxTitleLength characters or fewer',
      );
    }
    if (task.description.length > maxDescriptionLength) {
      return const ValidationFailure(
        'Description must be $maxDescriptionLength characters or fewer',
      );
    }
    if (task.payout < 0 || task.payout > maxPayout) {
      return const ValidationFailure('Payout must be between 0 and 1,00,000');
    }
    if (task.distanceKm < 0 || task.distanceKm > maxDistanceKm) {
      return const ValidationFailure('Distance must be between 0 and 500 km');
    }
    if (task.rating < 0 || task.rating > 5) {
      return const ValidationFailure('Rating must be between 1 and 5');
    }
    return null;
  }
}
