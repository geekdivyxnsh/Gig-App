import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart' show Either, Left, Unit;

import 'package:gig_task_manager/core/error/failures.dart';
import 'package:gig_task_manager/core/usecase/usecase.dart';
import 'package:gig_task_manager/features/earnings/domain/entities/earnings_profile.dart';
import 'package:gig_task_manager/features/earnings/domain/repositories/earnings_profile_repository.dart';

class WatchEarningsProfile {
  const WatchEarningsProfile(this._repository);

  final EarningsProfileRepository _repository;

  Stream<Either<Failure, EarningsProfile>> call(String userId) =>
      _repository.watchProfile(userId);
}

class SaveProfileParams extends Equatable {
  const SaveProfileParams({required this.userId, required this.profile});

  final String userId;
  final EarningsProfile profile;

  @override
  List<Object?> get props => [userId, profile];
}

/// Validates and saves the worker's running cost and daily goal.
class SaveEarningsProfile implements UseCase<Unit, SaveProfileParams> {
  const SaveEarningsProfile(this._repository);

  final EarningsProfileRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(SaveProfileParams params) async {
    final invalid = validate(params.profile);
    if (invalid != null) return Left(invalid);
    return _repository.saveProfile(
      params.userId,
      params.profile.copyWith(isSetUp: true),
    );
  }

  static ValidationFailure? validate(EarningsProfile profile) {
    final cost = profile.costPerKm;
    if (cost.isNaN || cost < 0 || cost > EarningsProfile.maxCostPerKm) {
      return const ValidationFailure('Cost per km must be between ₹0 and ₹50');
    }
    final goal = profile.dailyGoal;
    if (goal.isNaN || goal < 0 || goal > EarningsProfile.maxDailyGoal) {
      return const ValidationFailure(
        'Daily goal must be between ₹0 and ₹1,00,000',
      );
    }
    return null;
  }
}
