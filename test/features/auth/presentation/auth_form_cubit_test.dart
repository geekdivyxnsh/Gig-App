import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' show Left, Right;
import 'package:mocktail/mocktail.dart';

import 'package:gig_task_manager/core/error/failures.dart';
import 'package:gig_task_manager/core/presentation/submission_status.dart';
import 'package:gig_task_manager/features/auth/domain/entities/app_user.dart';
import 'package:gig_task_manager/features/auth/domain/usecases/send_password_reset.dart';
import 'package:gig_task_manager/features/auth/domain/usecases/sign_in.dart';
import 'package:gig_task_manager/features/auth/domain/usecases/sign_up.dart';
import 'package:gig_task_manager/features/auth/presentation/cubit/auth_form_cubit.dart';

class MockSignIn extends Mock implements SignIn {}

class MockSignUp extends Mock implements SignUp {}

class MockSendPasswordReset extends Mock implements SendPasswordReset {}

void main() {
  late MockSignIn signIn;

  const user = AppUser(id: 'u1', email: 'laura@gmail.com');
  const params = SignInParams(email: 'laura@gmail.com', password: 'secret1');

  setUpAll(() => registerFallbackValue(params));

  setUp(() => signIn = MockSignIn());

  AuthFormCubit buildCubit() => AuthFormCubit(
        signIn: signIn,
        signUp: MockSignUp(),
        sendPasswordReset: MockSendPasswordReset(),
      );

  blocTest<AuthFormCubit, AuthFormState>(
    'emits submitting then success on valid credentials',
    setUp: () =>
        when(() => signIn(any())).thenAnswer((_) async => const Right(user)),
    build: buildCubit,
    act: (cubit) =>
        cubit.signIn(email: params.email, password: params.password),
    expect: () => const [
      AuthFormState(status: SubmissionStatus.submitting),
      AuthFormState(status: SubmissionStatus.success),
    ],
  );

  blocTest<AuthFormCubit, AuthFormState>(
    'shows an error message for invalid credentials',
    setUp: () => when(() => signIn(any())).thenAnswer(
      (_) async => const Left(
        AuthFailure('Incorrect email or password. Please try again.'),
      ),
    ),
    build: buildCubit,
    act: (cubit) => cubit.signIn(email: params.email, password: 'wrong'),
    expect: () => const [
      AuthFormState(status: SubmissionStatus.submitting),
      AuthFormState(
        status: SubmissionStatus.failure,
        errorMessage: 'Incorrect email or password. Please try again.',
      ),
    ],
  );

  blocTest<AuthFormCubit, AuthFormState>(
    'clearError resets a failed state',
    build: buildCubit,
    seed: () => const AuthFormState(
      status: SubmissionStatus.failure,
      errorMessage: 'oops',
    ),
    act: (cubit) => cubit.clearError(),
    expect: () => const [AuthFormState()],
  );
}
