import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

import '../../infrastructure/firebase/firebase_service.dart';
import '../../infrastructure/supabase/supabase_service.dart';
import '../config/env_config.dart';
import '../logging/app_logger.dart';
import '../network/dio_client.dart';
import '../network/network_info.dart';
import '../security/biometric_service.dart';
import '../security/crypto_service.dart';
import '../security/session_manager.dart';
import '../storage/local_cache_service.dart';
import '../storage/secure_storage_service.dart';

/// Global service locator. Features resolve dependencies through this rather
/// than constructing them, enabling swap-in mocks for tests.
final GetIt sl = GetIt.instance;

/// Registers all cross-cutting infrastructure. Called once during bootstrap.
///
/// Feature modules add their own `register<Feature>Dependencies(sl)` functions
/// in later prompts; this only wires the foundation.
Future<void> configureDependencies({
  required EnvConfig env,
  required AppLogger logger,
  required SupabaseService supabase,
  required FirebaseService firebase,
  required LocalCacheService cache,
}) async {
  // ── Singletons provided by bootstrap ──────────────────────────────────────
  sl
    ..registerSingleton<EnvConfig>(env)
    ..registerSingleton<AppLogger>(logger)
    ..registerSingleton<SupabaseService>(supabase)
    ..registerSingleton<FirebaseService>(firebase)
    ..registerSingleton<LocalCacheService>(cache);

  // ── Storage / Security ─────────────────────────────────────────────────────
  sl
    ..registerLazySingleton<SecureStorageService>(SecureStorageService.new)
    ..registerLazySingleton<CryptoService>(CryptoService.new)
    ..registerLazySingleton<BiometricService>(BiometricService.new)
    ..registerLazySingleton<SessionManager>(
      () => SessionManager(timeout: env.sessionTimeout),
    );

  // ── Network ────────────────────────────────────────────────────────────────
  sl
    ..registerLazySingleton<NetworkInfo>(
      () => NetworkInfoImpl(InternetConnection.createInstance()),
    )
    ..registerLazySingleton<DioClient>(
      () => DioClient(
        env: env,
        logger: logger,
        tokenProvider: () async => supabase.accessToken,
        onRefresh: supabase.refreshSession,
      ),
    );
}
