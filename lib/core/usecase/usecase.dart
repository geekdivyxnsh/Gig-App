import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart' show Either;

import 'package:gig_task_manager/core/error/failures.dart';

/// A single application action. Returns either a [Failure] or a result [R].
abstract interface class UseCase<R, P> {
  Future<Either<Failure, R>> call(P params);
}

class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
