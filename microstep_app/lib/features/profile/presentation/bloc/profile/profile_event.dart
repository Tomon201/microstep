import 'package:equatable/equatable.dart';

import '../../../domain/entities/profile_entities.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => const [];
}

final class ProfileDashboardRequested extends ProfileEvent {
  const ProfileDashboardRequested({this.silent = false});

  final bool silent;

  @override
  List<Object?> get props => [silent];
}

final class ProfileDetailedStatsRequested extends ProfileEvent {
  const ProfileDetailedStatsRequested(this.period);

  final StatsPeriod period;

  @override
  List<Object?> get props => [period];
}

final class ProfileInfoUpdated extends ProfileEvent {
  const ProfileInfoUpdated({
    this.displayName,
    this.bio,
    this.avatarUrl,
    this.clearAvatar = false,
  });

  final String? displayName;
  final String? bio;
  final String? avatarUrl;
  final bool clearAvatar;

  @override
  List<Object?> get props => [displayName, bio, avatarUrl, clearAvatar];
}
