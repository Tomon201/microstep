import 'package:equatable/equatable.dart';

import 'exceptions.dart';

/// Domain-level Failures consumed by UseCases and BLoCs to render friendly UI
/// error states with a "Retry" CTA (no raw stacktraces or technical codes).
sealed class Failure extends Equatable {
  const Failure(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  factory Failure.fromException(Object error) {
    return switch (error) {
      NetworkException(:final message) => NetworkFailure(message),
      UnauthorizedException(:final message) => AuthFailure(message),
      InsufficientCoinsException(:final message) =>
        InsufficientCoinsFailure(message),
      AiGenerationException(:final message, :final statusCode) =>
        AiGenerationFailure(message, statusCode: statusCode),
      CacheException(:final message) => CacheFailure(message),
      ServerException(:final message, :final statusCode) =>
        ServerFailure(message, statusCode: statusCode),
      _ => ServerFailure(error.toString()),
    };
  }

  @override
  List<Object?> get props => [message, statusCode];
}

final class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.statusCode});
}

final class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'Нет подключения к интернету.',
  ]);
}

final class AuthFailure extends Failure {
  const AuthFailure([
    super.message = 'Сессия истекла. Войдите снова.',
  ]) : super(statusCode: 401);
}

final class InsufficientCoinsFailure extends Failure {
  const InsufficientCoinsFailure(super.message) : super(statusCode: 400);
}

final class AiGenerationFailure extends Failure {
  const AiGenerationFailure(super.message, {super.statusCode});
}

final class CacheFailure extends Failure {
  const CacheFailure([
    super.message = 'Данные недоступны в оффлайн-кэше.',
  ]);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// Lightweight, Dart 3 sealed Result type for Clean Architecture repositories
/// and use cases (`Success<T>` | `Err<T>`).
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Err<T>;

  T? get dataOrNull => switch (this) {
        Success<T>(:final data) => data,
        Err<T>() => null,
      };

  Failure? get failureOrNull => switch (this) {
        Success<T>() => null,
        Err<T>(:final failure) => failure,
      };

  R fold<R>({
    required R Function(Failure failure) onFailure,
    required R Function(T data) onSuccess,
  }) {
    return switch (this) {
      Success<T>(:final data) => onSuccess(data),
      Err<T>(:final failure) => onFailure(failure),
    };
  }

  Result<R> map<R>(R Function(T data) transform) {
    return switch (this) {
      Success<T>(:final data) => Success<R>(transform(data)),
      Err<T>(:final failure) => Err<R>(failure),
    };
  }
}

final class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}
