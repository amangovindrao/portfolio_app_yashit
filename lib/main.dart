import 'bootstrap.dart';

/// Application entry point. All startup logic lives in [bootstrap] so it can be
/// reused by flavor-specific entry points (main_dev.dart, main_prod.dart) and
/// integration tests.
Future<void> main() => bootstrap();
