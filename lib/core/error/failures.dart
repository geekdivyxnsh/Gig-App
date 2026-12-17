import 'package:equatable/equatable.dart';

/// Domain-level errors. Repositories convert data-layer exceptions into
/// [Failure]s so the presentation layer never sees Firebase types.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

final class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
