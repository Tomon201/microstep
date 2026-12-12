/// Low-level data-layer exceptions thrown by Remote/Local DataSources.
sealed class AppException implements Exception {
  const AppException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() =>
      '$runtimeType(statusCode: $statusCode, message: $message)';
}

final class ServerException extends AppException {
  const ServerException(super.message, {super.statusCode});
}

final class NetworkException extends AppException {
  const NetworkException([
    super.message = 'Нет подключения к интернету.',
  ]);
}

final class UnauthorizedException extends AppException {
  const UnauthorizedException([
    super.message = 'Требуется авторизация.',
  ]) : super(statusCode: 401);
}

final class InsufficientCoinsException extends AppException {
  const InsufficientCoinsException(super.message) : super(statusCode: 400);
}

final class AiGenerationException extends AppException {
  const AiGenerationException(super.message, {super.statusCode = 502});
}

final class CacheException extends AppException {
  const CacheException([
    super.message = 'Ошибка чтения локального кэша.',
  ]);
}
