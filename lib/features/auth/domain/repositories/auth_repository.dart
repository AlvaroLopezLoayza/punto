import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/auth_entity.dart';

/// Repository interface for authentication operations.
abstract class AuthRepository {
  /// Check if biometrics are available on the device.
  Future<Either<Failure, AuthMethod>> getAvailableBiometric();

  /// Authenticate using biometrics.
  Future<Either<Failure, AuthStatus>> authenticateWithBiometric();

  /// Check if PIN is set up.
  Future<Either<Failure, bool>> isPinSetup();

  /// Set up a new PIN.
  Future<Either<Failure, void>> setupPin(String pin);

  /// Verify the PIN.
  Future<Either<Failure, AuthStatus>> verifyPin(String pin);

  /// Get current auth settings.
  Future<Either<Failure, AuthSettings>> getAuthSettings();
}
