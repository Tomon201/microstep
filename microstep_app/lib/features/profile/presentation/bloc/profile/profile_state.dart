import 'package:equatable/equatable.dart';

import '../../../../auth/domain/entities/user_entity.dart';
import '../../../domain/entities/profile_entities.dart';

sealed class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => const [];
}

final class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

final class ProfileError extends ProfileState {
  const ProfileError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

final class ProfileLoaded extends ProfileState {
  const ProfileLoaded({
    required this.dashboard,
    this.detailedStats,
    this.selectedPeriod = StatsPeriod.week,
    this.isLoadingStats = false,
    this.isUpdating = false,
    this.actionError,
    this.lastUpdatedUser,
    this.updateRevision = 0,
  });

  final ProfileDashboardEntity dashboard;
  final ProfileDetailedStatsEntity? detailedStats;
  final StatsPeriod selectedPeriod;
  final bool isLoadingStats;
  final bool isUpdating;
  final String? actionError;
  final UserEntity? lastUpdatedUser;
  final int updateRevision;

  ProfileLoaded copyWith({
    ProfileDashboardEntity? dashboard,
    ProfileDetailedStatsEntity? detailedStats,
    StatsPeriod? selectedPeriod,
    bool? isLoadingStats,
    bool? isUpdating,
    String? actionError,
    bool clearActionError = false,
    UserEntity? lastUpdatedUser,
    bool clearLastUpdatedUser = false,
    int? updateRevision,
  }) {
    return ProfileLoaded(
      dashboard: dashboard ?? this.dashboard,
      detailedStats: detailedStats ?? this.detailedStats,
      selectedPeriod: selectedPeriod ?? this.selectedPeriod,
      isLoadingStats: isLoadingStats ?? this.isLoadingStats,
      isUpdating: isUpdating ?? this.isUpdating,
      actionError:
          clearActionError ? null : (actionError ?? this.actionError),
      lastUpdatedUser: clearLastUpdatedUser
          ? null
          : (lastUpdatedUser ?? this.lastUpdatedUser),
      updateRevision: updateRevision ?? this.updateRevision,
    );
  }

  @override
  List<Object?> get props => [
        dashboard,
        detailedStats,
        selectedPeriod,
        isLoadingStats,
        isUpdating,
        actionError,
        lastUpdatedUser,
        updateRevision,
      ];
}
