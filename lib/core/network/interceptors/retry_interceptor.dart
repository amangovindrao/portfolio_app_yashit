import 'dart:async';

import 'package:dio/dio.dart';

/// Retries idempotent requests on transient failures using exponential backoff.
///
/// Only network/timeout errors and 5xx responses are retried. 4xx errors are
/// considered client faults and are surfaced immediately.
class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required this.dio,
    this.maxRetries = 3,
    this.baseDelay = const Duration(milliseconds: 400),
  });

  final Dio dio;
  final int maxRetries;
  final Duration baseDelay;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final attempt = (err.requestOptions.extra['retry_attempt'] as int?) ?? 0;

    if (_shouldRetry(err) && attempt < maxRetries) {
      final nextAttempt = attempt + 1;
      final delay = baseDelay * (1 << attempt); // 400ms, 800ms, 1600ms…
      await Future<void>.delayed(delay);

      final options = err.requestOptions..extra['retry_attempt'] = nextAttempt;
      try {
        final response = await dio.fetch<dynamic>(options);
        return handler.resolve(response);
      } on DioException catch (e) {
        return handler.next(e);
      }
    }
    handler.next(err);
  }

  bool _shouldRetry(DioException err) {
    final method = err.requestOptions.method.toUpperCase();
    final isIdempotent = method == 'GET' || method == 'HEAD' || method == 'PUT';
    if (!isIdempotent) return false;

    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.connectionError) {
      return true;
    }
    final status = err.response?.statusCode ?? 0;
    return status >= 500 && status < 600;
  }
}
