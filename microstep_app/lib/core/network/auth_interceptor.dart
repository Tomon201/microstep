import 'dart:async';

import 'package:dio/dio.dart';

import '../storage/secure_token_storage.dart';
import 'api_endpoints.dart';

/// Attaches `Authorization: Bearer <access_token>` to outgoing API requests
/// and transparently refreshes expired tokens via `/auth/refresh` using
/// `QueuedInterceptor` so concurrent 401 responses don't race.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required TokenStorage tokenStorage,
    required Dio refreshDio,
    void Function()? onSessionExpired,
  })  : _tokenStorage = tokenStorage,
        _refreshDio = refreshDio,
        _onSessionExpired = onSessionExpired;

  final TokenStorage _tokenStorage;
  final Dio _refreshDio;
  final void Function()? _onSessionExpired;

  static const Set<String> _publicAuthPaths = {
    ApiEndpoints.login,
    ApiEndpoints.register,
    ApiEndpoints.refresh,
    ApiEndpoints.forgotPassword,
    ApiEndpoints.resetPassword,
  };

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final isPublicAuth = _publicAuthPaths.any(options.path.endsWith);
    if (!isPublicAuth) {
      final accessToken = await _tokenStorage.readAccessToken();
      if (accessToken != null && accessToken.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $accessToken';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final requestOptions = err.requestOptions;
    final alreadyRetried = requestOptions.extra['retried_after_refresh'] == true;
    final isAuthEndpoint = _publicAuthPaths.any(requestOptions.path.endsWith);

    if (statusCode == 401 && !alreadyRetried && !isAuthEndpoint) {
      final refreshToken = await _tokenStorage.readRefreshToken();
      if (refreshToken != null && refreshToken.isNotEmpty) {
        try {
          final refreshResponse = await _refreshDio.post<Map<String, dynamic>>(
            ApiEndpoints.refresh,
            data: {'refresh_token': refreshToken},
          );
          final body = refreshResponse.data;
          final newAccess = body?['access_token'] as String?;
          final newRefresh = body?['refresh_token'] as String?;

          if (newAccess != null && newRefresh != null) {
            await _tokenStorage.saveTokens(
              accessToken: newAccess,
              refreshToken: newRefresh,
            );
            requestOptions.headers['Authorization'] = 'Bearer $newAccess';
            requestOptions.extra['retried_after_refresh'] = true;

            final retryResponse = await _refreshDio.fetch<dynamic>(
              requestOptions,
            );
            return handler.resolve(retryResponse);
          }
        } catch (_) {
          await _tokenStorage.clearTokens();
          _onSessionExpired?.call();
        }
      } else {
        _onSessionExpired?.call();
      }
    }

    handler.next(err);
  }
}
