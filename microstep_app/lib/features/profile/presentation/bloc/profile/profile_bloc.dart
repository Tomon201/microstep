import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/usecases/usecase.dart';
import '../../../domain/usecases/profile_usecases.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc({
    required GetProfileDashboardUseCase getDashboard,
    required UpdateProfileUseCase updateProfile,
  })  : _getDashboard = getDashboard,
        _updateProfile = updateProfile,
        super(const ProfileLoading()) {
    on<ProfileDashboardRequested>(_onDashboardRequested);
    on<ProfileInfoUpdated>(_onInfoUpdated);
  }

  final GetProfileDashboardUseCase _getDashboard;
  final UpdateProfileUseCase _updateProfile;

  Future<void> _onDashboardRequested(
    ProfileDashboardRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const ProfileLoading());
    final res = await _getDashboard(const NoParams());
    res.fold(
      onFailure: (failure) => emit(ProfileError(failure.message)),
      onSuccess: (dashboard) => emit(ProfileLoaded(dashboard: dashboard)),
    );
  }

  Future<void> _onInfoUpdated(
    ProfileInfoUpdated event,
    Emitter<ProfileState> emit,
  ) async {
    final current = state;
    if (current is! ProfileLoaded) return;

    emit(current.copyWith(isUpdating: true, clearActionError: true));
    final res = await _updateProfile(
      UpdateProfileParams(
        displayName: event.displayName,
        bio: event.bio,
        avatarUrl: event.avatarUrl,
      ),
    );

    res.fold(
      onFailure: (failure) => emit(
        current.copyWith(
          isUpdating: false,
          actionError: failure.message,
        ),
      ),
      onSuccess: (updatedUser) => emit(
        current.copyWith(
          isUpdating: false,
          dashboard: current.dashboard.copyWith(
            displayName: updatedUser.displayName,
            bio: updatedUser.bio,
            avatarUrl: updatedUser.avatarUrl,
            coinsBalance: updatedUser.coinsBalance,
          ),
          clearActionError: true,
        ),
      ),
    );
  }
}
