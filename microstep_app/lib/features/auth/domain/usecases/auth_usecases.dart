import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/auth_session_entity.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

final class RegisterParams extends Equatable {
  const RegisterParams({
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

class RegisterUseCase implements UseCase<AuthSessionEntity, RegisterParams> {
  const RegisterUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<AuthSessionEntity>> call(RegisterParams params) =>
      _repository.register(
        username: params.username,
        password: params.password,
        displayName: params.displayName,
        email: params.email,
      );
}

final class LoginParams extends Equatable {
  const LoginParams({required this.username, required this.password});

  final String username;
  final String password;

  @override
  List<Object?> get props => [username, password];
}

class LoginUseCase implements UseCase<AuthSessionEntity, LoginParams> {
  const LoginUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<AuthSessionEntity>> call(LoginParams params) =>
      _repository.login(username: params.username, password: params.password);
}

class GuestLoginUseCase implements UseCase<AuthSessionEntity, NoParams> {
  const GuestLoginUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<AuthSessionEntity>> call(NoParams params) =>
      _repository.loginAsGuest();
}

class GetCurrentUserUseCase implements UseCase<UserEntity, NoParams> {
  const GetCurrentUserUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<UserEntity>> call(NoParams params) =>
      _repository.getCurrentUser();
}

final class BindEmailParams extends Equatable {
  const BindEmailParams({
    required this.email,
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

class BindEmailUseCase implements UseCase<UserEntity, BindEmailParams> {
  const BindEmailUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<UserEntity>> call(BindEmailParams params) =>
      _repository.bindEmail(
        email: params.email,
        username: params.username,
        password: params.password,
        displayName: params.displayName,
      );
}

class ForgotPasswordUseCase
    implements UseCase<PasswordResetDispatchEntity, String> {
  const ForgotPasswordUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<PasswordResetDispatchEntity>> call(String email) =>
      _repository.forgotPassword(email);
}

final class ResetPasswordParams extends Equatable {
  const ResetPasswordParams({
    required this.resetToken,
    required this.newPassword,
  });

  final String resetToken;
  final String newPassword;

  @override
  List<Object?> get props => [resetToken, newPassword];
}

class ResetPasswordUseCase implements UseCase<String, ResetPasswordParams> {
  const ResetPasswordUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<String>> call(ResetPasswordParams params) =>
      _repository.resetPassword(
        resetToken: params.resetToken,
        newPassword: params.newPassword,
      );
}

final class ChangePasswordParams extends Equatable {
  const ChangePasswordParams({
    required this.currentPassword,
    required this.newPassword,
  });

  final String currentPassword;
  final String newPassword;

  @override
  List<Object?> get props => [currentPassword, newPassword];
}

class ChangePasswordUseCase implements UseCase<String, ChangePasswordParams> {
  const ChangePasswordUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<String>> call(ChangePasswordParams params) =>
      _repository.changePassword(
        currentPassword: params.currentPassword,
        newPassword: params.newPassword,
      );
}

class LogoutUseCase implements UseCase<void, NoParams> {
  const LogoutUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) => _repository.logout();
}
