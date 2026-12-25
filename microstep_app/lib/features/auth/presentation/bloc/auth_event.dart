import 'package:equatable/equatable.dart';

import '../../domain/entities/user_entity.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => const [];
}

final class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

final class AuthLoginSubmitted extends AuthEvent {
  const AuthLoginSubmitted({required this.username, required this.password});

  final String username;
  final String password;

  @override
  List<Object?> get props => [username, password];
}

final class AuthRegisterSubmitted extends AuthEvent {
  const AuthRegisterSubmitted({
    required this.username,
    required this.password,
    this.displayName,
    this.email,
  });

  final String username;
  final String password;
  final String? displayName;
  final String? email;

  @override
  List<Object?> get props => [username, password, displayName, email];
}

final class AuthGuestLoginRequested extends AuthEvent {
  const AuthGuestLoginRequested();
}

final class AuthBindEmailSubmitted extends AuthEvent {
  const AuthBindEmailSubmitted(
    this.email, {
    this.username,
    this.password,
    this.displayName,
  });

  final String email;
  final String? username;
  final String? password;
  final String? displayName;

  @override
  List<Object?> get props => [email, username, password, displayName];
}

final class AuthForgotPasswordSubmitted extends AuthEvent {
  const AuthForgotPasswordSubmitted(this.email);
  final String email;

  @override
  List<Object?> get props => [email];
}

final class AuthResetPasswordSubmitted extends AuthEvent {
  const AuthResetPasswordSubmitted({
    required this.resetToken,
    required this.newPassword,
  });

  final String resetToken;
  final String newPassword;

  @override
  List<Object?> get props => [resetToken, newPassword];
}

final class AuthAccountUpdateSubmitted extends AuthEvent {
  const AuthAccountUpdateSubmitted({
    this.displayName,
    this.username,
    this.email,
    this.clearEmail = false,
    this.bio,
    this.avatarUrl,
    this.clearAvatar = false,
  });

  final String? displayName;
  final String? username;
  final String? email;
  final bool clearEmail;
  final String? bio;
  final String? avatarUrl;
  final bool clearAvatar;

  @override
  List<Object?> get props => [
        displayName,
        username,
        email,
        clearEmail,
        bio,
        avatarUrl,
        clearAvatar,
      ];
}

final class AuthChangePasswordSubmitted extends AuthEvent {
  const AuthChangePasswordSubmitted({
    required this.currentPassword,
    required this.newPassword,
  });

  final String currentPassword;
  final String newPassword;

  @override
  List<Object?> get props => [currentPassword, newPassword];
}

/// Allows Lesson / Quizlet / Wallet / Profile BLoCs to push fresh XP, coins,
/// and streak updates into the global signed-in user state immediately.
final class AuthUserSnapshotUpdated extends AuthEvent {
  const AuthUserSnapshotUpdated({
    this.user,
    this.xpTotal,
    this.coinsBalance,
    this.currentStreak,
  });

  final UserEntity? user;
  final int? xpTotal;
  final int? coinsBalance;
  final int? currentStreak;

  @override
  List<Object?> get props => [user, xpTotal, coinsBalance, currentStreak];
}

final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

final class AuthSessionExpiredDetected extends AuthEvent {
  const AuthSessionExpiredDetected();
}

final class AuthErrorCleared extends AuthEvent {
  const AuthErrorCleared();
}
