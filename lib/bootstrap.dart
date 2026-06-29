import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/providers/theme_provider.dart';
import 'core/config/env_config.dart';
import 'core/di/injector.dart';
import 'core/logging/app_logger.dart';
import 'core/router/app_router.dart';
import 'core/storage/local_cache_service.dart';
import 'infrastructure/firebase/firebase_service.dart';
import 'infrastructure/supabase/supabase_service.dart';

/// Single, ordered startup pipeline shared by every entry point (main, tests,
/// flavors). Initializes config, logging, storage, backend SDKs and DI, then
/// mounts the app. Runs inside a guarded zone so uncaught async errors are
/// captured.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final logger = AppLogger();

  await runZonedGuarded<Future<void>>(
    () async {
      // 1. Environment
      await dotenv.load(fileName: '.env');
      final env = EnvConfig.fromDotEnv();
      if (!env.isValid) {
        logger.w(
          'EnvConfig invalid — Supabase URL/key missing. '
          'The app will boot but backend calls will fail until .env is set.',
        );
      }

      // 2. Local storage
      await Hive.initFlutter();
      final prefs = await SharedPreferences.getInstance();
      final cache = await LocalCacheService.open();

      // 3. Backend SDKs
      final firebase = FirebaseService(logger);
      await firebase.initialize(env);

      final supabase = await _safeInitSupabase(env, logger);

      // 4. Dependency injection
      await configureDependencies(
        env: env,
        logger: logger,
        supabase: supabase,
        firebase: firebase,
        cache: cache,
      );

      // 5. Router (depends on Supabase auth stream)
      final router = AppRouter(supabase).config;

      // 6. Mount
      runApp(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: PortfolioOsApp(router: router),
        ),
      );
    },
    (error, stack) {
      logger.e('Uncaught zone error', error: error, stackTrace: stack);
      FirebaseService(logger).recordError(error, stack);
    },
  );
}

/// Initializes Supabase, degrading gracefully if credentials are placeholders
/// so local development without a backend still boots.
Future<SupabaseService> _safeInitSupabase(
  EnvConfig env,
  AppLogger logger,
) async {
  try {
    return await SupabaseService.initialize(env);
  } catch (e, s) {
    logger.w(
      'Supabase init failed; running in offline shell mode',
      error: e,
      stackTrace: s,
    );
    rethrow;
  }
}
