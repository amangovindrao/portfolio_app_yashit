import 'package:equatable/equatable.dart';

/// Domain-level error representation.
///
/// Failures are the *only* error type allowed to cross the data → domain →
/// presentation boundary. Raw exceptions are caught in the data layer and
/// mapped into a [Failure] so the UI never deals with transport details.
sealed class Failure extends Equatable implements Exception {
  const Failure({required this.message, this.code, this.cause});

  /// Human-friendly, localizable message safe to show in the UI.
  final String message;

  /// Optional machine-readable code (e.g. `auth/invalid-credentials`).
  final String? code;

  /// The underlying error, retained for logging only (never shown to users).
  final Object? cause;

  @override
  List<Object?> get props => [message, code];
}

/// Network/transport failures (no connection, timeouts, 5xx, etc.).
class NetworkFailure extends Failure {
  const NetworkFailure({required super.message, super.code, super.cause});
}

/// Server returned a structured error (4xx with a body, RPC error, etc.).
class ServerFailure extends Failure {
  const ServerFailure({
    required super.message,
    super.code,
    super.cause,
    this.statusCode,
  });

  final int? statusCode;

  @override
  List<Object?> get props => [message, code, statusCode];
}

/// Authentication / authorization failures.
class AuthFailure extends Failure {
  const AuthFailure({required super.message, super.code, super.cause});
}

/// Local cache / database failures.
class CacheFailure extends Failure {
  const CacheFailure({required super.message, super.code, super.cause});
}

/// Input validation failures (surface per-field errors when available).
class ValidationFailure extends Failure {
  const ValidationFailure({
    required super.message,
    super.code,
    super.cause,
    this.fieldErrors = const {},
  });

  final Map<String, String> fieldErrors;

  @override
  List<Object?> get props => [message, code, fieldErrors];
}

/// Permission / RLS / role failures.
class PermissionFailure extends Failure {
  const PermissionFailure({required super.message, super.code, super.cause});
}

/// Fallback for anything not otherwise classified.
class UnknownFailure extends Failure {
  const UnknownFailure({
    super.message = 'Something went wrong. Please try again.',
    super.code,
    super.cause,
  });
}
