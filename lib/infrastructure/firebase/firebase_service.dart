import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import '../../core/config/env_config.dart';
import '../../core/logging/app_logger.dart';

/// Initializes Firebase and wires Crashlytics as the global error sink.
///
/// NOTE: `flutterfire configure` must be run to generate `firebase_options.dart`
/// and platform config files. Until then this initializes with default options
/// and degrades gracefully so the app still boots in local development.
class FirebaseService {
  FirebaseService(this._logger);

  final AppLogger _logger;
  bool _initialized = false;

  Future<void> initialize(EnvConfig env) async {
    try {
      await Firebase.initializeApp();
      _initialized = true;

      if (env.enableCrashlytics && !kIsWeb) {
        await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
          env.environment.isProduction,
        );

        // Route uncaught Flutter framework errors to Crashlytics.
        FlutterError.onError =
            FirebaseCrashlytics.instance.recordFlutterFatalError;

        // Route uncaught async errors to Crashlytics.
        PlatformDispatcher.instance.onError = (error, stack) {
          FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
          return true;
        };
      }
    } on Object catch (e, s) {
      // Firebase isn't configured yet — log and continue (non-fatal).
      _logger.w('Firebase init skipped/failed', error: e, stackTrace: s);
    }
  }

  Future<void> recordError(Object error, StackTrace stack) async {
    if (!_initialized) return;
    await FirebaseCrashlytics.instance.recordError(error, stack);
  }

  bool get isInitialized => _initialized;
}
