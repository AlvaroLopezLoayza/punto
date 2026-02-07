/// Authentication status and method information.
enum AuthMethod {
  /// Fingerprint authentication.
  fingerprint,

  /// Face recognition authentication.
  face,

  /// PIN authentication.
  pin,

  /// No authentication method available.
  none,
}

/// Result of an authentication attempt.
enum AuthStatus {
  /// Authentication successful.
  authenticated,

  /// Authentication failed.
  failed,

  /// User cancelled authentication.
  cancelled,

  /// Too many failed attempts.
  lockedOut,

  /// No authentication configured.
  notConfigured,
}

/// User settings for authentication.
class AuthSettings {
  /// Whether biometric auth is enabled.
  final bool biometricEnabled;

  /// Whether PIN auth is set up.
  final bool pinEnabled;

  /// Available biometric method.
  final AuthMethod availableMethod;

  const AuthSettings({
    this.biometricEnabled = false,
    this.pinEnabled = false,
    this.availableMethod = AuthMethod.none,
  });

  AuthSettings copyWith({
    bool? biometricEnabled,
    bool? pinEnabled,
    AuthMethod? availableMethod,
  }) {
    return AuthSettings(
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      pinEnabled: pinEnabled ?? this.pinEnabled,
      availableMethod: availableMethod ?? this.availableMethod,
    );
  }
}
