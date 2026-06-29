import 'package:dio/dio.dart';

import 'exceptions.dart';
import 'failures.dart';

/// Converts low-level exceptions (Dio, Supabase, cache, etc.) into typed
/// [Failure]s. This is the single choke-point for error classification, so the
/// rest of the app never inspects raw exception types.
abstract final class ErrorMapper {
  ErrorMapper._();

  static Failure map(Object error, [StackTrace? stackTrace]) {
    if (error is Failure) return error;

    if (error is DioException) return _fromDio(error);

    if (error is UnauthorizedException) {
      return AuthFailure(
        message: error.message,
        code: error.code,
        cause: error,
      );
    }
    if (error is ValidationException) {
      return ValidationFailure(
        message: error.message,
        code: error.code,
        cause: error,
        fieldErrors: error.fieldErrors,
      );
    }
    if (error is NetworkException) {
      return NetworkFailure(
        message: error.message,
        code: error.code,
        cause: error,
      );
    }
    if (error is TimeoutException) {
      return NetworkFailure(
        message: 'The request timed out. Please try again.',
        code: error.code,
        cause: error,
      );
    }
    if (error is ServerException) {
      return ServerFailure(
        message: error.message,
        code: error.code,
        cause: error,
        statusCode: error.statusCode,
      );
    }
    if (error is CacheException) {
      return CacheFailure(
        message: error.message,
        code: error.code,
        cause: error,
      );
    }

    return UnknownFailure(cause: error);
  }

  static Failure _fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkFailure(
          message: 'The request timed out. Please try again.',
          code: 'network/timeout',
          cause: e,
        );
      case DioExceptionType.connectionError:
        return const NetworkFailure(
          message: 'No internet connection. Check your network and retry.',
          code: 'network/offline',
        );
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        if (status == 401 || status == 403) {
          return AuthFailure(
            message: 'Your session is no longer valid. Please sign in again.',
            code: 'auth/unauthorized',
            cause: e,
          );
        }
        return ServerFailure(
          message: 'The server returned an error ($status).',
          code: 'server/$status',
          cause: e,
          statusCode: status,
        );
      case DioExceptionType.cancel:
        return const NetworkFailure(
          message: 'The request was cancelled.',
          code: 'network/cancelled',
        );
      case DioExceptionType.badCertificate:
        return const NetworkFailure(
          message: 'A secure connection could not be established.',
          code: 'network/bad-certificate',
        );
      case DioExceptionType.unknown:
        return UnknownFailure(cause: e);
    }
  }
}
