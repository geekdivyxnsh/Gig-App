import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart' show Either;

import 'package:gig_task_manager/core/error/failures.dart';
import 'package:gig_task_manager/core/usecase/usecase.dart';
import 'package:gig_task_manager/features/auth/domain/entities/app_user.dart';
import 'package:gig_task_manager/features/auth/domain/repositories/auth_repository.dart';

class SignUp implements UseCase<AppUser, SignUpParams> {
  const SignUp(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, AppUser>> call(SignUpParams params) =>
      _repository.signUp(
        name: params.name,
        email: params.email,
        password: params.password,
      );
}

class SignUpParams extends Equatable {
  const SignUpParams({
    required this.name,
    required this.email,
    required this.password,
  });

  final String name;
  final String email;
  final String password;

  @override
  List<Object?> get props => [name, email, password];
}
