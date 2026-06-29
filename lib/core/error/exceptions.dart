/// Low-level exceptions thrown inside the data layer.
///
/// These never reach the UI directly — [ErrorMapper] converts them into
/// [Failure]s at the repository boundary.
class AppException implements Exception {
  const AppException(this.message, {this.code, this.cause});
  final String message;
  final String? code;
  final Object? cause;

  @override
  String toString() => 'AppException($code): $message';
}

class NetworkException extends AppException {
  const NetworkException(super.message, {super.code, super.cause});
}

class TimeoutException extends AppException {
  const TimeoutException(super.message, {super.code, super.cause});
}

class ServerException extends AppException {
  const ServerException(
    super.message, {
    super.code,
    super.cause,
    this.statusCode,
  });
  final int? statusCode;
}

class UnauthorizedException extends AppException {
  const UnauthorizedException(super.message, {super.code, super.cause});
}

class CacheException extends AppException {
  const CacheException(super.message, {super.code, super.cause});
}

class ValidationException extends AppException {
  const ValidationException(
    super.message, {
    super.code,
    super.cause,
    this.fieldErrors = const {},
  });
  final Map<String, String> fieldErrors;
}
