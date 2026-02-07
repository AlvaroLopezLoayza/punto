import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/password_entry.dart';

/// Repository interface for password operations.
/// Defined in domain layer, implemented in data layer.
abstract class PasswordRepository {
  /// Get all stored passwords.
  Future<Either<Failure, List<PasswordEntry>>> getAllPasswords();

  /// Get a single password by ID.
  Future<Either<Failure, PasswordEntry>> getPasswordById(String id);

  /// Add a new password entry.
  Future<Either<Failure, PasswordEntry>> addPassword(PasswordEntry entry);

  /// Update an existing password entry.
  Future<Either<Failure, PasswordEntry>> updatePassword(PasswordEntry entry);

  /// Delete a password entry by ID.
  Future<Either<Failure, void>> deletePassword(String id);

  /// Search passwords by title or description.
  Future<Either<Failure, List<PasswordEntry>>> searchPasswords(String query);
}
