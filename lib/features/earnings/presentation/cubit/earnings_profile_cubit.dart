import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gig_task_manager/features/earnings/domain/entities/earnings_profile.dart';
import 'package:gig_task_manager/features/earnings/domain/usecases/earnings_profile_usecases.dart';

class EarningsProfileState extends Equatable {
  const EarningsProfileState({
    this.profile = EarningsProfile.defaults,
    this.isSaving = false,
    this.errorMessage,
  });

  final EarningsProfile profile;
  final bool isSaving;
  final String? errorMessage;

  EarningsProfileState copyWith({
    EarningsProfile? profile,
    bool? isSaving,
    String? Function()? errorMessage,
  }) {
    return EarningsProfileState(
      profile: profile ?? this.profile,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [profile, isSaving, errorMessage];
}

/// Keeps the signed-in worker's Real Earnings settings in sync.
class EarningsProfileCubit extends Cubit<EarningsProfileState> {
  EarningsProfileCubit({
    required this.userId,
    required WatchEarningsProfile watchProfile,
    required SaveEarningsProfile saveProfile,
  })  : _watchProfile = watchProfile,
        _saveProfile = saveProfile,
        super(const EarningsProfileState());

  final String userId;
  final WatchEarningsProfile _watchProfile;
  final SaveEarningsProfile _saveProfile;
  StreamSubscription<void>? _subscription;

  void subscribe() {
    _subscription?.cancel();
    _subscription = _watchProfile(userId).listen(
      (result) => result.fold(
        (failure) => emit(state.copyWith(errorMessage: () => failure.message)),
        (profile) => emit(
          state.copyWith(profile: profile, errorMessage: () => null),
        ),
      ),
    );
  }

  /// Saves [profile]; returns true on success. The screen updates right away.
  Future<bool> save(EarningsProfile profile) async {
    final previous = state.profile;
    emit(
      state.copyWith(
        profile: profile.copyWith(isSetUp: true),
        isSaving: true,
        errorMessage: () => null,
      ),
    );
    final result = await _saveProfile(
      SaveProfileParams(userId: userId, profile: profile),
    );
    return result.fold(
      (failure) {
        emit(
          state.copyWith(
            profile: previous,
            isSaving: false,
            errorMessage: () => failure.message,
          ),
        );
        return false;
      },
      (_) {
        emit(state.copyWith(isSaving: false));
        return true;
      },
    );
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
