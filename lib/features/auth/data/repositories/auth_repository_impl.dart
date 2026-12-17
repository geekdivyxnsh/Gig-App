import 'package:fpdart/fpdart.dart' show Either, Left, Right, Unit, unit;

import 'package:gig_task_manager/core/error/exceptions.dart';
import 'package:gig_task_manager/core/error/failures.dart';
import 'package:gig_task_manager/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:gig_task_manager/features/auth/domain/entities/app_user.dart';
import 'package:gig_task_manager/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote);

  final AuthRemoteDataSource _remote;

  @override
  Stream<AppUser?> authStateChanges() => _remote.authStateChanges();

  @override
  Future<Either<Failure, AppUser>> signIn({
    required String email,
    required String password,
  }) =>
      _guard(() => _remote.signIn(email: email, password: password));

  @override
  Future<Either<Failure, AppUser>> signUp({
    required String name,
    required String email,
    required String password,
  }) =>
      _guard(
        () => _remote.signUp(name: name, email: email, password: password),
      );

  @override
  Future<Either<Failure, Unit>> signOut() => _guard(() async {
        await _remote.signOut();
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> sendPasswordReset(String email) =>
      _guard(() async {
        await _remote.sendPasswordReset(email);
        return unit;
      });

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (_) {
      return const Left(
        AuthFailure('Something went wrong. Please try again.'),
      );
    }
  }
}
