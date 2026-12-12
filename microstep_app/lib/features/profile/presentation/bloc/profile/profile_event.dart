import 'package:equatable/equatable.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => const [];
}

final class ProfileDashboardRequested extends ProfileEvent {
  const ProfileDashboardRequested();
}

final class ProfileInfoUpdated extends ProfileEvent {
  const ProfileInfoUpdated({
    this.displayName,
    this.bio,
    this.avatarUrl,
  });

  final String? displayName;
  final String? bio;
  final String? avatarUrl;

  @override
  List<Object?> get props => [displayName, bio, avatarUrl];
}
