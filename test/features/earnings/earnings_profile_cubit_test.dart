import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' show Left, Right, unit;
import 'package:mocktail/mocktail.dart';

import 'package:gig_task_manager/core/error/failures.dart';
import 'package:gig_task_manager/features/earnings/domain/entities/earnings_profile.dart';
import 'package:gig_task_manager/features/earnings/domain/usecases/earnings_profile_usecases.dart';
import 'package:gig_task_manager/features/earnings/presentation/cubit/earnings_profile_cubit.dart';

class MockWatchEarningsProfile extends Mock implements WatchEarningsProfile {}

class MockSaveEarningsProfile extends Mock implements SaveEarningsProfile {}

void main() {
  late MockWatchEarningsProfile watch;
  late MockSaveEarningsProfile save;

  const saved = EarningsProfile(
    vehicle: VehicleType.electric,
    costPerKm: 0.5,
    dailyGoal: 800,
  );

  setUpAll(() {
    registerFallbackValue(
      const SaveProfileParams(userId: 'u1', profile: EarningsProfile.defaults),
    );
  });

  setUp(() {
    watch = MockWatchEarningsProfile();
    save = MockSaveEarningsProfile();
  });

  EarningsProfileCubit build() => EarningsProfileCubit(
        userId: 'u1',
        watchProfile: watch,
        saveProfile: save,
      );

  blocTest<EarningsProfileCubit, EarningsProfileState>(
    'shows the saved settings from the stream',
    setUp: () => when(() => watch('u1'))
        .thenAnswer((_) => Stream.value(const Right(saved))),
    build: build,
    act: (cubit) => cubit.subscribe(),
    expect: () => [const EarningsProfileState(profile: saved)],
  );

  blocTest<EarningsProfileCubit, EarningsProfileState>(
    'saves and marks the profile as set up',
    setUp: () =>
        when(() => save(any())).thenAnswer((_) async => const Right(unit)),
    build: build,
    act: (cubit) => cubit.save(saved),
    expect: () => [
      const EarningsProfileState(profile: saved, isSaving: true),
      const EarningsProfileState(profile: saved),
    ],
    verify: (_) => verify(
      () => save(const SaveProfileParams(userId: 'u1', profile: saved)),
    ).called(1),
  );

  blocTest<EarningsProfileCubit, EarningsProfileState>(
    'rolls back and shows the error when saving fails',
    setUp: () => when(() => save(any())).thenAnswer(
      (_) async => const Left(ValidationFailure('Too high')),
    ),
    build: build,
    act: (cubit) => cubit.save(saved),
    expect: () => [
      const EarningsProfileState(profile: saved, isSaving: true),
      const EarningsProfileState(errorMessage: 'Too high'),
    ],
  );
}
