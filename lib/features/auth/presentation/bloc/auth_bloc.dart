import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gig_task_manager/core/usecase/usecase.dart';
import 'package:gig_task_manager/features/auth/domain/entities/app_user.dart';
import 'package:gig_task_manager/features/auth/domain/usecases/sign_out.dart';
import 'package:gig_task_manager/features/auth/domain/usecases/watch_auth_state.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// App-wide session bloc: is anyone signed in, and who.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required WatchAuthState watchAuthState,
    required SignOut signOut,
  })  : _watchAuthState = watchAuthState,
        _signOut = signOut,
        super(const AuthState.unknown()) {
    on<AuthSubscriptionRequested>(_onSubscriptionRequested);
    on<AuthSignOutRequested>(_onSignOutRequested);
  }

  final WatchAuthState _watchAuthState;
  final SignOut _signOut;

  Future<void> _onSubscriptionRequested(
    AuthSubscriptionRequested event,
    Emitter<AuthState> emit,
  ) =>
      emit.forEach<AppUser?>(
        _watchAuthState(),
        onData: (user) => user == null
            ? const AuthState.unauthenticated()
            : AuthState.authenticated(user),
        onError: (_, __) => const AuthState.unauthenticated(),
      );

  Future<void> _onSignOutRequested(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    // The auth stream emits `null` afterwards, which updates the state.
    await _signOut(const NoParams());
  }
}
