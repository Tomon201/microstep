import 'package:equatable/equatable.dart';

import '../../domain/entities/user_entity.dart';

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

final class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
    this.infoMessage,
    this.infoCode,
    this.debugResetToken,
    this.isActionInProgress = false,
    this.actionCounter = 0,
  });

  final AuthStatus status;
  final UserEntity? user;
  final String? errorMessage;
  final String? infoMessage;
  final String? infoCode;
  final String? debugResetToken;
  final bool isActionInProgress;
  final int actionCounter;

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null;

  bool get isGuest => user?.isGuest ?? false;

  bool get isRegisteredUser => isAuthenticated && !isGuest;

  AuthState copyWith({
    AuthStatus? status,
    UserEntity? user,
    bool clearUser = false,
    String? errorMessage,
    bool clearError = false,
    String? infoMessage,
    String? infoCode,
    bool clearInfo = false,
    String? debugResetToken,
    bool? isActionInProgress,
    int? actionCounter,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfo ? null : (infoMessage ?? this.infoMessage),
      infoCode: clearInfo ? null : (infoCode ?? this.infoCode),
      debugResetToken: debugResetToken ?? this.debugResetToken,
      isActionInProgress: isActionInProgress ?? this.isActionInProgress,
      actionCounter: actionCounter ?? this.actionCounter,
    );
  }

  @override
  List<Object?> get props => [
        status,
        user,
        errorMessage,
        infoMessage,
        infoCode,
        debugResetToken,
        isActionInProgress,
        actionCounter,
      ];
}
