import 'package:equatable/equatable.dart';

import 'user_entity.dart';

class AuthSessionEntity extends Equatable {
  const AuthSessionEntity({
    required this.accessToken,
    required this.refreshToken,
    this.tokenType = 'bearer',
    required this.user,
  });

  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final UserEntity user;

  @override
  List<Object?> get props => [accessToken, refreshToken, tokenType, user];
}

class PasswordResetDispatchEntity extends Equatable {
  const PasswordResetDispatchEntity({
    required this.message,
    this.debugResetToken,
  });

  final String message;
  final String? debugResetToken;

  @override
  List<Object?> get props => [message, debugResetToken];
}
