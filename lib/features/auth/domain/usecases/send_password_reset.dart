import 'package:fpdart/fpdart.dart' show Either, Unit;

import 'package:gig_task_manager/core/error/failures.dart';
import 'package:gig_task_manager/core/usecase/usecase.dart';
import 'package:gig_task_manager/features/auth/domain/repositories/auth_repository.dart';

class SendPasswordReset implements UseCase<Unit, String> {
  const SendPasswordReset(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String email) =>
      _repository.sendPasswordReset(email);
}
