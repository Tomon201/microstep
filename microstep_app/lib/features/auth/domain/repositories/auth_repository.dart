import '../../../../core/errors/failures.dart';
import '../entities/auth_session_entity.dart';
import '../entities/user_entity.dart';

abstract interface class AuthRepository {
  Stream<void> get onSessionExpired;

  Future<bool> hasSavedTokens();

  Future<Result<AuthSessionEntity>> register({
    required String username,
    required String password,
    String? displayName,
    String? email,
  });

  Future<Result<AuthSessionEntity>> login({
    required String username,
    required String password,
  });

  Future<Result<AuthSessionEntity>> loginAsGuest();

  Future<Result<UserEntity>> getCurrentUser();

  Future<Result<UserEntity>> bindEmail({
    required String email,
    String? username,
    String? password,
    String? displayName,
  });

  Future<Result<PasswordResetDispatchEntity>> forgotPassword(String email);

  Future<Result<String>> resetPassword({
    required String resetToken,
    required String newPassword,
  });

  Future<Result<String>> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<Result<void>> logout();
}
