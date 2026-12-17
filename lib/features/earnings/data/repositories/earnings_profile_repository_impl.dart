import 'package:fpdart/fpdart.dart' show Either, Left, Right, Unit, unit;

import 'package:gig_task_manager/core/error/exceptions.dart';
import 'package:gig_task_manager/core/error/failures.dart';
import 'package:gig_task_manager/features/earnings/data/datasources/earnings_profile_data_source.dart';
import 'package:gig_task_manager/features/earnings/domain/entities/earnings_profile.dart';
import 'package:gig_task_manager/features/earnings/domain/repositories/earnings_profile_repository.dart';

class EarningsProfileRepositoryImpl implements EarningsProfileRepository {
  const EarningsProfileRepositoryImpl(this._dataSource);

  final EarningsProfileDataSource _dataSource;

  @override
  Stream<Either<Failure, EarningsProfile>> watchProfile(String userId) async* {
    try {
      await for (final profile in _dataSource.watchProfile(userId)) {
        yield Right(profile);
      }
    } on ServerException catch (e) {
      yield Left(ServerFailure(e.message));
    } catch (_) {
      yield const Left(ServerFailure('Could not load your earnings settings.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> saveProfile(
    String userId,
    EarningsProfile profile,
  ) async {
    try {
      await _dataSource.saveProfile(userId, profile);
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(
        ServerFailure('Could not save your settings. Please try again.'),
      );
    }
  }
}
