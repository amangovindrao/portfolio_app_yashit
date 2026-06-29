import 'package:dio/dio.dart';

import '../config/env_config.dart';
import '../logging/app_logger.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/logging_interceptor.dart';
import 'interceptors/retry_interceptor.dart';

/// Configures and exposes the shared [Dio] instance used for any custom HTTP
/// calls (e.g. Supabase Edge Functions). Supabase's own SDK manages its own
/// transport; this client is for everything else.
class DioClient {
  DioClient({
    required EnvConfig env,
    required AppLogger logger,
    required Future<String?> Function() tokenProvider,
    required Future<String?> Function() onRefresh,
  }) {
    _dio = Dio(
      BaseOptions(
        baseUrl: env.apiBaseUrl,
        connectTimeout: env.apiConnectTimeout,
        receiveTimeout: env.apiReceiveTimeout,
        headers: const {'Content-Type': 'application/json'},
        responseType: ResponseType.json,
      ),
    );

    _dio.interceptors.addAll([
      AuthInterceptor(tokenProvider: tokenProvider, onRefresh: onRefresh),
      RetryInterceptor(dio: _dio),
      if (!env.environment.isProduction) LoggingInterceptor(logger),
    ]);
  }

  late final Dio _dio;
  Dio get instance => _dio;
}
