import 'package:dio/dio.dart';

import '../../logging/app_logger.dart';

/// Logs request/response metadata. Sensitive headers are redacted and bodies
/// are only logged at trace level to avoid leaking PII in production.
class LoggingInterceptor extends Interceptor {
  LoggingInterceptor(this._logger);

  final AppLogger _logger;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.d('→ ${options.method} ${options.uri}');
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _logger.d('← ${response.statusCode} ${response.requestOptions.uri}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.w(
      '✗ ${err.response?.statusCode ?? 'ERR'} ${err.requestOptions.uri}',
      error: err.message,
    );
    handler.next(err);
  }
}
