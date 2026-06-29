import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'app_environment.dart';

/// Strongly-typed, immutable accessor over the loaded `.env` file.
///
/// Nothing in the app reads `dotenv` directly. Every environment value is
/// funnelled through [EnvConfig] so we get:
///  * a single source of truth,
///  * type-safe parsing with sane defaults,
///  * easy mocking in tests (just construct an [EnvConfig]).
class EnvConfig {
  const EnvConfig({
    required this.environment,
    required this.appName,
    required this.supabaseUrl,
    required this.supabaseAnonKey,
    required this.apiBaseUrl,
    required this.apiConnectTimeout,
    required this.apiReceiveTimeout,
    required this.sessionTimeout,
    required this.maxLoginAttempts,
    required this.loginLockout,
    required this.enableCrashlytics,
    required this.enableAnalytics,
    required this.enableBiometrics,
  });

  /// Builds an [EnvConfig] from the already-loaded [dotenv] map.
  factory EnvConfig.fromDotEnv() {
    String str(String key, {String fallback = ''}) =>
        dotenv.maybeGet(key)?.trim() ?? fallback;

    int integer(String key, {required int fallback}) =>
        int.tryParse(dotenv.maybeGet(key)?.trim() ?? '') ?? fallback;

    bool boolean(String key, {bool fallback = false}) {
      final raw = dotenv.maybeGet(key)?.trim().toLowerCase();
      if (raw == null) return fallback;
      return raw == 'true' || raw == '1' || raw == 'yes';
    }

    return EnvConfig(
      environment: AppEnvironment.fromString(str('APP_ENV')),
      appName: str('APP_NAME', fallback: 'PortfolioOS'),
      supabaseUrl: str('SUPABASE_URL'),
      supabaseAnonKey: str('SUPABASE_ANON_KEY'),
      apiBaseUrl: str('API_BASE_URL'),
      apiConnectTimeout: Duration(
        milliseconds: integer('API_CONNECT_TIMEOUT_MS', fallback: 20000),
      ),
      apiReceiveTimeout: Duration(
        milliseconds: integer('API_RECEIVE_TIMEOUT_MS', fallback: 20000),
      ),
      sessionTimeout: Duration(
        minutes: integer('SESSION_TIMEOUT_MINUTES', fallback: 30),
      ),
      maxLoginAttempts: integer('MAX_LOGIN_ATTEMPTS', fallback: 5),
      loginLockout: Duration(
        minutes: integer('LOGIN_LOCKOUT_MINUTES', fallback: 15),
      ),
      enableCrashlytics: boolean('ENABLE_CRASHLYTICS', fallback: true),
      enableAnalytics: boolean('ENABLE_ANALYTICS', fallback: true),
      enableBiometrics: boolean('ENABLE_BIOMETRICS', fallback: true),
    );
  }

  final AppEnvironment environment;
  final String appName;

  final String supabaseUrl;
  final String supabaseAnonKey;

  final String apiBaseUrl;
  final Duration apiConnectTimeout;
  final Duration apiReceiveTimeout;

  final Duration sessionTimeout;
  final int maxLoginAttempts;
  final Duration loginLockout;

  final bool enableCrashlytics;
  final bool enableAnalytics;
  final bool enableBiometrics;

  /// Fails fast at startup if mandatory secrets are missing.
  bool get isValid =>
      supabaseUrl.isNotEmpty &&
      supabaseAnonKey.isNotEmpty &&
      !supabaseUrl.contains('your-project');
}
