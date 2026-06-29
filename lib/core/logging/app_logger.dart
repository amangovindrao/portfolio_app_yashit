import 'package:logger/logger.dart';

/// Thin, app-wide logging facade over the `logger` package.
///
/// Centralising logging lets us:
///  * silence verbose logs in release builds,
///  * forward errors to Crashlytics from one place,
///  * swap the implementation without touching call sites.
class AppLogger {
  AppLogger({bool verbose = true})
    : _logger = Logger(
        level: verbose ? Level.trace : Level.warning,
        printer: PrettyPrinter(
          methodCount: 0,
          errorMethodCount: 6,
          lineLength: 100,
          colors: true,
          printEmojis: true,
          dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
        ),
      );

  final Logger _logger;

  void t(Object? message) => _logger.t(message);
  void d(Object? message) => _logger.d(message);
  void i(Object? message) => _logger.i(message);
  void w(Object? message, {Object? error, StackTrace? stackTrace}) =>
      _logger.w(message, error: error, stackTrace: stackTrace);
  void e(Object? message, {Object? error, StackTrace? stackTrace}) =>
      _logger.e(message, error: error, stackTrace: stackTrace);
  void f(Object? message, {Object? error, StackTrace? stackTrace}) =>
      _logger.f(message, error: error, stackTrace: stackTrace);
}
