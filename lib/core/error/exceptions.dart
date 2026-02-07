// Custom exceptions for the application.
// These are thrown by data layer and caught/converted to Failures.

/// Exception thrown when secure storage operations fail.
class StorageException implements Exception {
  final String message;
  final Object? originalError;

  const StorageException({required this.message, this.originalError});

  @override
  String toString() => 'StorageException: $message';
}

/// Exception thrown when authentication fails.
class AuthenticationException implements Exception {
  final String message;
  final AuthErrorType type;

  const AuthenticationException({
    required this.message,
    this.type = AuthErrorType.unknown,
  });

  @override
  String toString() => 'AuthenticationException($type): $message';
}

/// Types of authentication errors.
enum AuthErrorType {
  /// Biometrics not available on device.
  biometricNotAvailable,

  /// Biometrics not enrolled.
  biometricNotEnrolled,

  /// User cancelled authentication.
  userCancelled,

  /// Too many failed attempts.
  lockedOut,

  /// Permanent lockout.
  permanentlyLockedOut,

  /// PIN is incorrect.
  incorrectPin,

  /// PIN not set up.
  pinNotSetup,

  /// Unknown authentication error.
  unknown,
}

/// Exception thrown when validation fails.
class ValidationException implements Exception {
  final String message;
  final Map<String, String>? fieldErrors;

  const ValidationException({required this.message, this.fieldErrors});

  @override
  String toString() => 'ValidationException: $message';
}
