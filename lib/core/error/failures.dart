// Core error types for the application.
// Uses sealed classes for exhaustive pattern matching.

/// Base class for all failures in the application.
abstract class Failure {
  final String message;
  final String? code;

  const Failure({required this.message, this.code});

  @override
  String toString() => 'Failure($code): $message';
}

/// Failure related to secure storage operations.
class StorageFailure extends Failure {
  const StorageFailure({required super.message, super.code = 'STORAGE_ERROR'});
}

/// Failure related to authentication (biometric/PIN).
class AuthenticationFailure extends Failure {
  const AuthenticationFailure({
    required super.message,
    super.code = 'AUTH_ERROR',
  });
}

/// Failure related to form validation.
class ValidationFailure extends Failure {
  final Map<String, String>? fieldErrors;

  const ValidationFailure({
    required super.message,
    super.code = 'VALIDATION_ERROR',
    this.fieldErrors,
  });
}

/// Failure when a resource is not found.
class NotFoundFailure extends Failure {
  const NotFoundFailure({
    required super.message,
    super.code = 'NOT_FOUND',
  });
}

/// Unexpected failure for unhandled errors.
class UnexpectedFailure extends Failure {
  final Object? originalError;

  const UnexpectedFailure({
    required super.message,
    super.code = 'UNEXPECTED_ERROR',
    this.originalError,
  });
}
