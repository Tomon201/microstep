import '../../domain/entities/auth_session_entity.dart';
import 'user_model.dart';

class AuthTokensModel extends AuthSessionEntity {
  const AuthTokensModel({
    required super.accessToken,
    required super.refreshToken,
    super.tokenType,
    required UserModel super.user,
  });

  factory AuthTokensModel.fromJson(Map<String, dynamic> json) {
    return AuthTokensModel(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
      tokenType: (json['token_type'] as String?) ?? 'bearer',
      user: UserModel.fromJson(
        Map<String, dynamic>.from(json['user'] as Map),
      ),
    );
  }
}

class PasswordResetDispatchModel extends PasswordResetDispatchEntity {
  const PasswordResetDispatchModel({
    required super.message,
    super.debugResetToken,
  });

  factory PasswordResetDispatchModel.fromJson(Map<String, dynamic> json) {
    return PasswordResetDispatchModel(
      message: (json['message'] as String?) ?? '',
      debugResetToken: json['debug_reset_token'] as String?,
    );
  }
}
