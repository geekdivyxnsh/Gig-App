import 'package:fpdart/fpdart.dart' show Either, Unit;

import 'package:gig_task_manager/core/error/failures.dart';
import 'package:gig_task_manager/features/auth/domain/entities/app_user.dart';

abstract interface class AuthRepository {
  /// Emits the signed-in user, or `null` when signed out.
  Stream<AppUser?> authStateChanges();

  Future<Either<Failure, AppUser>> signIn({
    required String email,
    required String password,
  });

  Future<Either<Failure, AppUser>> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<Either<Failure, Unit>> signOut();

  Future<Either<Failure, Unit>> sendPasswordReset(String email);
}
