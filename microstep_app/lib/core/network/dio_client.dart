import 'dart:async';

import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../errors/exceptions.dart';
import '../storage/secure_token_storage.dart';
import 'auth_interceptor.dart';

/// Core HTTP client (`core/network/dio_client.dart`) used by all Feature
/// RemoteDataSources.
///
/// Configured with 65s timeouts to tolerate Render free-tier cold starts (~50s)
/// and AI course generation (5–15s), automatic JWT refresh, and domain-friendly
/// exception mapping.
class DioClient {
  DioClient({
    required TokenStorage tokenStorage,
    Dio? dio,
    String baseUrl = AppConfig.apiBaseUrl,
  }) {
    final baseOptions = BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      sendTimeout: AppConfig.sendTimeout,
      headers: const {
        'Accept': 'application/json',
      },
    );

    final refreshDio = Dio(baseOptions);
    _dio = dio ?? Dio(baseOptions);
    _dio.interceptors.add(
      AuthInterceptor(
        tokenStorage: tokenStorage,
        refreshDio: refreshDio,
        onSessionExpired: () {
          if (!_sessionExpiredController.isClosed) {
            _sessionExpiredController.add(null);
          }
        },
      ),
    );
  }

  late final Dio _dio;
  final StreamController<void> _sessionExpiredController =
      StreamController<void>.broadcast();

  Dio get rawDio => _dio;

  /// Emits when a 401 occurs and token refresh fails so `AuthBloc` can
  /// cleanly transition to unauthenticated state.
  Stream<void> get onSessionExpired => _sessionExpiredController.stream;

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.get<T>(
        path,
        queryParameters: _cleanQuery(queryParameters),
        options: options,
        cancelToken: cancelToken,
      );
      return response.data as T;
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Future<T> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.post<T>(
        path,
        data: data,
        queryParameters: _cleanQuery(queryParameters),
        options: options,
        cancelToken: cancelToken,
      );
      return response.data as T;
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Future<T> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.patch<T>(
        path,
        data: data,
        queryParameters: _cleanQuery(queryParameters),
        options: options,
      );
      return response.data as T;
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Future<T> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.put<T>(
        path,
        data: data,
        queryParameters: _cleanQuery(queryParameters),
        options: options,
      );
      return response.data as T;
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Future<T?> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.delete<T>(
        path,
        data: data,
        queryParameters: _cleanQuery(queryParameters),
        options: options,
      );
      return response.data;
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Map<String, dynamic>? _cleanQuery(Map<String, dynamic>? params) {
    if (params == null) return null;
    final cleaned = <String, dynamic>{};
    for (final entry in params.entries) {
      if (entry.value != null) {
        cleaned[entry.key] = entry.value;
      }
    }
    return cleaned;
  }

  AppException _mapDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ServerException(
          'Сервер просыпается или отвечает слишком долго. Попробуйте повторить.',
          statusCode: 504,
        );
      case DioExceptionType.connectionError:
        return const NetworkException(
          'Нет подключения к интернету. Проверьте сеть.',
        );
      case DioExceptionType.cancel:
        return const ServerException('Запрос был отменён.');
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
      case DioExceptionType.badResponse:
        final status = error.response?.statusCode;
        final detail = _extractDetailMessage(error.response?.data);

        if (status == 401) {
          return UnauthorizedException(
            detail ?? 'Неверный логин/пароль или сессия истекла.',
          );
        }
        if (status == 400 &&
            detail != null &&
            (detail.toLowerCase().contains('монет') ||
                detail.toLowerCase().contains('coin'))) {
          return InsufficientCoinsException(detail);
        }
        if (status == 502 &&
            error.requestOptions.path.contains('/ai/')) {
          return AiGenerationException(
            detail ?? 'Не удалось сгенерировать курс через ИИ. Повторите попытку.',
            statusCode: status,
          );
        }
        if (status == null) {
          return const NetworkException(
            'Не удалось связаться с сервером. Проверьте подключение.',
          );
        }
        return ServerException(
          detail ?? 'Ошибка сервера. Попробуйте ещё раз.',
          statusCode: status,
        );
    }
  }

  String? _extractDetailMessage(Object? data) {
    if (data is Map) {
      final detail = data['detail'];
      if (detail is String && detail.trim().isNotEmpty) {
        return detail.trim();
      }
      if (detail is List && detail.isNotEmpty) {
        final first = detail.first;
        if (first is Map && first['msg'] is String) {
          return first['msg'] as String;
        }
      }
      final message = data['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }
    }
    return null;
  }

  void dispose() {
    _sessionExpiredController.close();
  }
}
