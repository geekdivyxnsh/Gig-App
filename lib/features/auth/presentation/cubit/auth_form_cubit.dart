import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gig_task_manager/core/presentation/submission_status.dart';
import 'package:gig_task_manager/features/auth/domain/usecases/send_password_reset.dart';
import 'package:gig_task_manager/features/auth/domain/usecases/sign_in.dart';
import 'package:gig_task_manager/features/auth/domain/usecases/sign_up.dart';

/// Handles submission of the login / register forms.
/// Navigation after success is handled by [AuthBloc] (session listener).
class AuthFormCubit extends Cubit<AuthFormState> {
  AuthFormCubit({
    required SignIn signIn,
    required SignUp signUp,
    required SendPasswordReset sendPasswordReset,
  })  : _signIn = signIn,
        _signUp = signUp,
        _sendPasswordReset = sendPasswordReset,
        super(const AuthFormState());

  final SignIn _signIn;
  final SignUp _signUp;
  final SendPasswordReset _sendPasswordReset;

  Future<void> signIn({required String email, required String password}) async {
    if (state.status.isSubmitting) return;
    emit(const AuthFormState(status: SubmissionStatus.submitting));

    final result =
        await _signIn(SignInParams(email: email, password: password));
    if (isClosed) return;

    emit(
      result.fold(
        (failure) => AuthFormState(
          status: SubmissionStatus.failure,
          errorMessage: failure.message,
        ),
        (_) => const AuthFormState(status: SubmissionStatus.success),
      ),
    );
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    if (state.status.isSubmitting) return;
    emit(const AuthFormState(status: SubmissionStatus.submitting));

    final result = await _signUp(
      SignUpParams(name: name, email: email, password: password),
    );
    if (isClosed) return;

    emit(
      result.fold(
        (failure) => AuthFormState(
          status: SubmissionStatus.failure,
          errorMessage: failure.message,
        ),
        (_) => const AuthFormState(status: SubmissionStatus.success),
      ),
    );
  }

  Future<void> sendPasswordReset(String email) async {
    if (state.status.isSubmitting) return;
    emit(const AuthFormState(status: SubmissionStatus.submitting));

    final result = await _sendPasswordReset(email);
    if (isClosed) return;

    emit(
      result.fold(
        (failure) => AuthFormState(
          status: SubmissionStatus.failure,
          errorMessage: failure.message,
        ),
        (_) => AuthFormState(
          infoMessage: 'Password reset link sent to ${email.trim()}',
        ),
      ),
    );
  }

  /// Clears a stale error once the user starts editing again.
  void clearError() {
    if (state.errorMessage != null) emit(const AuthFormState());
  }
}

class AuthFormState extends Equatable {
  const AuthFormState({
    this.status = SubmissionStatus.initial,
    this.errorMessage,
    this.infoMessage,
  });

  final SubmissionStatus status;
  final String? errorMessage;
  final String? infoMessage;

  @override
  List<Object?> get props => [status, errorMessage, infoMessage];
}
