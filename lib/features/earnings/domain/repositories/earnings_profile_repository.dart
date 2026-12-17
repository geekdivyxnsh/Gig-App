import 'package:fpdart/fpdart.dart' show Either, Unit;

import 'package:gig_task_manager/core/error/failures.dart';
import 'package:gig_task_manager/features/earnings/domain/entities/earnings_profile.dart';

abstract interface class EarningsProfileRepository {
  /// Live settings for [userId]; [EarningsProfile.defaults] until saved.
  Stream<Either<Failure, EarningsProfile>> watchProfile(String userId);

  Future<Either<Failure, Unit>> saveProfile(
    String userId,
    EarningsProfile profile,
  );
}
