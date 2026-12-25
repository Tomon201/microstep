import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/usecases/usecase.dart';
import '../../../domain/entities/profile_entities.dart';
import '../../../domain/usecases/profile_usecases.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc({
    required GetProfileDashboardUseCase getDashboard,
    required UpdateProfileUseCase updateProfile,
    GetProfileDetailedStatsUseCase? getDetailedStats,
  })  : _getDashboard = getDashboard,
        _updateProfile = updateProfile,
        _getDetailedStats = getDetailedStats,
        super(const ProfileLoading()) {
    on<ProfileDashboardRequested>(_onDashboardRequested);
    on<ProfileDetailedStatsRequested>(_onDetailedStatsRequested);
    on<ProfileInfoUpdated>(_onInfoUpdated);
  }

  final GetProfileDashboardUseCase _getDashboard;
  final UpdateProfileUseCase _updateProfile;
  final GetProfileDetailedStatsUseCase? _getDetailedStats;

  Future<void> _onDashboardRequested(
    ProfileDashboardRequested event,
    Emitter<ProfileState> emit,
  ) async {
    final current = state;
    final selectedPeriod =
        current is ProfileLoaded ? current.selectedPeriod : StatsPeriod.week;

    if (!event.silent || current is! ProfileLoaded) {
      emit(const ProfileLoading());
    }

    final res = await _getDashboard(const NoParams());
    if (res.isFailure) {
      if (current is ProfileLoaded && event.silent) {
        emit(current.copyWith(actionError: res.failureOrNull!.message));
      } else {
        emit(ProfileError(res.failureOrNull!.message));
      }
      return;
    }

    final dashboard = res.dataOrNull!;
    ProfileDetailedStatsEntity? detailedStats =
        current is ProfileLoaded ? current.detailedStats : null;
    if (_getDetailedStats != null) {
      final statsRes = await _getDetailedStats(selectedPeriod);
      if (statsRes.isSuccess) {
        detailedStats = statsRes.dataOrNull;
      }
    }

    emit(
      ProfileLoaded(
        dashboard: dashboard,
        detailedStats: detailedStats,
        selectedPeriod: selectedPeriod,
        updateRevision: current is ProfileLoaded ? current.updateRevision : 0,
      ),
    );
  }

  Future<void> _onDetailedStatsRequested(
    ProfileDetailedStatsRequested event,
    Emitter<ProfileState> emit,
  ) async {
    final current = state;
    if (current is! ProfileLoaded || _getDetailedStats == null) return;

    emit(
      current.copyWith(
        selectedPeriod: event.period,
        isLoadingStats: true,
        clearActionError: true,
      ),
    );

    final res = await _getDetailedStats(event.period);
    final latest = state;
    if (latest is! ProfileLoaded) return;

    res.fold(
      onFailure: (failure) => emit(
        latest.copyWith(
          isLoadingStats: false,
          actionError: failure.message,
        ),
      ),
      onSuccess: (stats) => emit(
        latest.copyWith(
          detailedStats: stats,
          selectedPeriod: event.period,
          isLoadingStats: false,
          clearActionError: true,
        ),
      ),
    );
  }

  Future<void> _onInfoUpdated(
    ProfileInfoUpdated event,
    Emitter<ProfileState> emit,
  ) async {
    final current = state;
    if (current is! ProfileLoaded) return;

    emit(
      current.copyWith(
        isUpdating: true,
        clearActionError: true,
        clearLastUpdatedUser: true,
      ),
    );
    final res = await _updateProfile(
      UpdateProfileParams(
        displayName: event.displayName,
        bio: event.bio,
        avatarUrl: event.avatarUrl,
        clearAvatar: event.clearAvatar,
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
            username: updatedUser.username,
            displayName: updatedUser.displayName,
            bio: updatedUser.bio,
            avatarUrl: updatedUser.avatarUrl,
            clearAvatarUrl:
                event.clearAvatar || (updatedUser.avatarUrl?.isEmpty ?? true),
            coinsBalance: updatedUser.coinsBalance,
            email: updatedUser.email,
            clearEmail: updatedUser.email?.isEmpty ?? true,
            isGuest: updatedUser.isGuest,
          ),
          lastUpdatedUser: updatedUser,
          updateRevision: current.updateRevision + 1,
          clearActionError: true,
        ),
      ),
    );
  }
}
