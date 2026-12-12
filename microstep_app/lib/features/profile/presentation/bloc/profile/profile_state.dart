import 'package:equatable/equatable.dart';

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
    this.isUpdating = false,
    this.actionError,
  });

  final ProfileDashboardEntity dashboard;
  final bool isUpdating;
  final String? actionError;

  ProfileLoaded copyWith({
    ProfileDashboardEntity? dashboard,
    bool? isUpdating,
    String? actionError,
    bool clearActionError = false,
  }) {
    return ProfileLoaded(
      dashboard: dashboard ?? this.dashboard,
      isUpdating: isUpdating ?? this.isUpdating,
      actionError:
          clearActionError ? null : (actionError ?? this.actionError),
    );
  }

  @override
  List<Object?> get props => [dashboard, isUpdating, actionError];
}
