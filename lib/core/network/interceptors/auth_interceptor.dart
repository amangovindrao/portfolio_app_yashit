import 'package:dio/dio.dart';

/// Injects the current access token into every outbound request and triggers a
/// token refresh on `401` responses.
///
/// The token providers are injected as callbacks so this interceptor has zero
/// knowledge of *where* tokens come from (Supabase, secure storage, etc.),
/// keeping the network layer decoupled from auth.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this.tokenProvider, required this.onRefresh});

  /// Returns the current access token, or null when signed out.
  final Future<String?> Function() tokenProvider;

  /// Attempts to refresh the session. Returns the new token, or null on failure.
  final Future<String?> Function() onRefresh;

  bool _isRefreshing = false;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await tokenProvider();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final status = err.response?.statusCode;
    final alreadyRetried = err.requestOptions.extra['retried_auth'] == true;

    if (status == 401 && !alreadyRetried && !_isRefreshing) {
      _isRefreshing = true;
      try {
        final newToken = await onRefresh();
        if (newToken != null && newToken.isNotEmpty) {
          final req = err.requestOptions
            ..headers['Authorization'] = 'Bearer $newToken'
            ..extra['retried_auth'] = true;

          final dio = Dio(BaseOptions(baseUrl: req.baseUrl));
          final response = await dio.fetch<dynamic>(req);
          return handler.resolve(response);
        }
      } on Object catch (_) {
        // Fall through to propagate the original error.
      } finally {
        _isRefreshing = false;
      }
    }
    handler.next(err);
  }
}
