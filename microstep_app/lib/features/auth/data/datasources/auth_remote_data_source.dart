import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/auth_tokens_model.dart';
import '../models/user_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<AuthTokensModel> register({
    required String username,
    required String password,
    String? displayName,
    String? email,
  });

  Future<AuthTokensModel> login({
    required String username,
    required String password,
  });

  Future<AuthTokensModel> loginAsGuest();

  Future<UserModel> getMe();

  Future<UserModel> bindEmail({
    required String email,
    String? username,
    String? password,
    String? displayName,
  });

  Future<PasswordResetDispatchModel> forgotPassword(String email);

  Future<String> resetPassword({
    required String resetToken,
    required String newPassword,
  });

  Future<String> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}

final class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<AuthTokensModel> register({
    required String username,
    required String password,
    String? displayName,
    String? email,
  }) async {
    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.register,
      data: {
        'username': username.trim(),
        'password': password,
        'display_name':
            (displayName != null && displayName.trim().isNotEmpty)
                ? displayName.trim()
                : null,
        'email': (email != null && email.trim().isNotEmpty)
            ? email.trim()
            : null,
      },
    );
    return AuthTokensModel.fromJson(json);
  }

  @override
  Future<AuthTokensModel> login({
    required String username,
    required String password,
  }) async {
    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.login,
      data: {
        'username': username.trim(),
        'password': password,
      },
    );
    return AuthTokensModel.fromJson(json);
  }

  @override
  Future<AuthTokensModel> loginAsGuest() async {
    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.authGuest,
    );
    return AuthTokensModel.fromJson(json);
  }

  @override
  Future<UserModel> getMe() async {
    final json = await _dioClient.get<Map<String, dynamic>>(
      ApiEndpoints.authMe,
    );
    return UserModel.fromJson(json);
  }

  @override
  Future<UserModel> bindEmail({
    required String email,
    String? username,
    String? password,
    String? displayName,
  }) async {
    final body = <String, dynamic>{
      'email': email.trim(),
    };
    if (username != null && username.trim().isNotEmpty) {
      body['username'] = username.trim();
    }
    if (password != null && password.isNotEmpty) {
      body['password'] = password;
    }
    if (displayName != null && displayName.trim().isNotEmpty) {
      body['display_name'] = displayName.trim();
    }
    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.bindEmail,
      data: body,
    );
    return UserModel.fromJson(json);
  }

  @override
  Future<PasswordResetDispatchModel> forgotPassword(String email) async {
    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.forgotPassword,
      data: {'email': email.trim()},
    );
    return PasswordResetDispatchModel.fromJson(json);
  }

  @override
  Future<String> resetPassword({
    required String resetToken,
    required String newPassword,
  }) async {
    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.resetPassword,
      data: {
        'reset_token': resetToken.trim(),
        'new_password': newPassword,
      },
    );
    return (json['message'] as String?) ?? 'Пароль успешно обновлён.';
  }

  @override
  Future<String> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.changePassword,
      data: {
        'current_password': currentPassword,
        'new_password': newPassword,
      },
    );
    return (json['message'] as String?) ?? 'Пароль успешно изменён.';
  }
}
