import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/auth_entity.dart';

/// Data source interface for authentication.
abstract class AuthLocalDataSource {
  /// Check available biometric types.
  Future<AuthMethod> getAvailableBiometric();

  /// Check if device can use biometrics.
  Future<bool> canCheckBiometrics();

  /// Authenticate with biometrics.
  Future<bool> authenticateWithBiometric(String localizedReason);

  /// Check if PIN is set up.
  Future<bool> isPinSetup();

  /// Save hashed PIN.
  Future<void> savePin(String pin);

  /// Verify PIN against stored hash.
  Future<bool> verifyPin(String pin);

  /// Get remaining lockout time in seconds (0 if not locked).
  Future<int> getLockoutRemainingSeconds();

  /// Reset failed attempts (after successful auth).
  Future<void> resetFailedAttempts();
}

/// Implementation using local_auth and flutter_secure_storage.
class LocalAuthDataSource implements AuthLocalDataSource {
  final LocalAuthentication _localAuth;
  final FlutterSecureStorage _storage;

  static const String _pinKey = 'auth_pin_hash';
  static const String _saltKey = 'auth_salt';
  static const String _failedAttemptsKey = 'auth_failed_attempts';
  static const String _lockoutUntilKey = 'auth_lockout_until';

  /// Maximum failed attempts before lockout.
  static const int maxFailedAttempts = 5;

  /// Lockout duration after max attempts.
  static const Duration lockoutDuration = Duration(minutes: 5);

  LocalAuthDataSource({
    LocalAuthentication? localAuth,
    FlutterSecureStorage? storage,
  })  : _localAuth = localAuth ?? LocalAuthentication(),
        _storage = storage ?? const FlutterSecureStorage();

  /// Get Android-specific options.
  AndroidOptions get _androidOptions => const AndroidOptions(
        encryptedSharedPreferences: true,
      );

  /// Get iOS-specific options.
  IOSOptions get _iosOptions => const IOSOptions(
        accessibility: KeychainAccessibility.first_unlock_this_device,
      );

  @override
  Future<AuthMethod> getAvailableBiometric() async {
    try {
      final canAuth = await _localAuth.canCheckBiometrics;
      if (!canAuth) {
        return AuthMethod.none;
      }

      final availableBiometrics = await _localAuth.getAvailableBiometrics();

      if (availableBiometrics.contains(BiometricType.face)) {
        return AuthMethod.face;
      } else if (availableBiometrics.contains(BiometricType.fingerprint)) {
        return AuthMethod.fingerprint;
      } else if (availableBiometrics.contains(BiometricType.strong)) {
        return AuthMethod.fingerprint;
      }

      return AuthMethod.none;
    } on PlatformException {
      return AuthMethod.none;
    }
  }

  @override
  Future<bool> canCheckBiometrics() async {
    try {
      return await _localAuth.canCheckBiometrics;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> authenticateWithBiometric(String localizedReason) async {
    try {
      final authenticated = await _localAuth.authenticate(
        localizedReason: localizedReason,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false, // Allow device credentials as fallback
        ),
      );
      return authenticated;
    } on PlatformException catch (e) {
      _handlePlatformException(e);
      return false;
    }
  }

  @override
  Future<bool> isPinSetup() async {
    try {
      final pinHash = await _storage.read(
        key: _pinKey,
        aOptions: _androidOptions,
        iOptions: _iosOptions,
      );
      return pinHash != null && pinHash.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<void> savePin(String pin) async {
    try {
      // Generate or get existing salt
      final salt = await _getOrCreateSalt();
      final hash = _hashPinWithSalt(pin, salt);
      await _storage.write(
        key: _pinKey,
        value: hash,
        aOptions: _androidOptions,
        iOptions: _iosOptions,
      );
      // Reset failed attempts on new PIN
      await resetFailedAttempts();
    } catch (e) {
      throw AuthenticationException(
        message: 'Error al guardar el PIN',
        type: AuthErrorType.unknown,
      );
    }
  }

  @override
  Future<bool> verifyPin(String pin) async {
    try {
      // Check if locked out
      final lockoutRemaining = await getLockoutRemainingSeconds();
      if (lockoutRemaining > 0) {
        throw AuthenticationException(
          message: 'Bloqueado por ${(lockoutRemaining / 60).ceil()} minutos',
          type: AuthErrorType.lockedOut,
        );
      }

      final storedHash = await _storage.read(
        key: _pinKey,
        aOptions: _androidOptions,
        iOptions: _iosOptions,
      );

      if (storedHash == null) {
        throw const AuthenticationException(
          message: 'PIN no configurado',
          type: AuthErrorType.pinNotSetup,
        );
      }

      final salt = await _getSalt();
      if (salt == null) {
        throw const AuthenticationException(
          message: 'Error de configuración',
          type: AuthErrorType.unknown,
        );
      }

      final inputHash = _hashPinWithSalt(pin, salt);
      final isCorrect = storedHash == inputHash;

      if (isCorrect) {
        await resetFailedAttempts();
      } else {
        await _incrementFailedAttempts();
      }

      return isCorrect;
    } catch (e) {
      if (e is AuthenticationException) {
        rethrow;
      }
      throw AuthenticationException(
        message: 'Error al verificar el PIN',
        type: AuthErrorType.unknown,
      );
    }
  }

  @override
  Future<int> getLockoutRemainingSeconds() async {
    try {
      final lockoutUntilStr = await _storage.read(
        key: _lockoutUntilKey,
        aOptions: _androidOptions,
        iOptions: _iosOptions,
      );

      if (lockoutUntilStr == null) return 0;

      final lockoutUntil = DateTime.parse(lockoutUntilStr);
      final now = DateTime.now();

      if (now.isAfter(lockoutUntil)) {
        // Lockout expired, reset
        await resetFailedAttempts();
        return 0;
      }

      return lockoutUntil.difference(now).inSeconds;
    } catch (e) {
      return 0;
    }
  }

  @override
  Future<void> resetFailedAttempts() async {
    await _storage.delete(
      key: _failedAttemptsKey,
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );
    await _storage.delete(
      key: _lockoutUntilKey,
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );
  }

  /// Get or create a unique salt for this device.
  Future<String> _getOrCreateSalt() async {
    var salt = await _getSalt();
    if (salt == null) {
      // Generate cryptographically secure random salt
      final random = Random.secure();
      final saltBytes = List<int>.generate(32, (_) => random.nextInt(256));
      salt = base64.encode(saltBytes);
      await _storage.write(
        key: _saltKey,
        value: salt,
        aOptions: _androidOptions,
        iOptions: _iosOptions,
      );
    }
    return salt;
  }

  /// Get existing salt.
  Future<String?> _getSalt() async {
    return await _storage.read(
      key: _saltKey,
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );
  }

  /// Hash PIN with salt using SHA-256.
  String _hashPinWithSalt(String pin, String salt) {
    final bytes = utf8.encode(salt + pin + salt); // salt-pin-salt for extra security
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Increment failed attempts and set lockout if needed.
  Future<void> _incrementFailedAttempts() async {
    final attemptsStr = await _storage.read(
      key: _failedAttemptsKey,
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );

    int attempts = int.tryParse(attemptsStr ?? '0') ?? 0;
    attempts++;

    await _storage.write(
      key: _failedAttemptsKey,
      value: attempts.toString(),
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );

    // Set lockout if max attempts reached
    if (attempts >= maxFailedAttempts) {
      final lockoutUntil = DateTime.now().add(lockoutDuration);
      await _storage.write(
        key: _lockoutUntilKey,
        value: lockoutUntil.toIso8601String(),
        aOptions: _androidOptions,
        iOptions: _iosOptions,
      );
    }
  }

  /// Handle platform exceptions from local_auth.
  void _handlePlatformException(PlatformException e) {
    switch (e.code) {
      case 'NotAvailable':
        throw const AuthenticationException(
          message: 'Autenticación biométrica no disponible',
          type: AuthErrorType.biometricNotAvailable,
        );
      case 'NotEnrolled':
        throw const AuthenticationException(
          message: 'No hay biométricos registrados',
          type: AuthErrorType.biometricNotEnrolled,
        );
      case 'LockedOut':
        throw const AuthenticationException(
          message: 'Demasiados intentos fallidos',
          type: AuthErrorType.lockedOut,
        );
      case 'PermanentlyLockedOut':
        throw const AuthenticationException(
          message: 'Dispositivo bloqueado permanentemente',
          type: AuthErrorType.permanentlyLockedOut,
        );
      default:
        throw AuthenticationException(
          message: e.message ?? 'Error de autenticación',
          type: AuthErrorType.unknown,
        );
    }
  }
}
