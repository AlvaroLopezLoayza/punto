import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/password_entry.dart';
import '../repositories/password_repository.dart';

/// Use case for updating an existing password.
class UpdatePassword {
  final PasswordRepository repository;

  UpdatePassword(this.repository);

  Future<Either<Failure, PasswordEntry>> call(PasswordEntry entry) {
    return repository.updatePassword(entry);
  }
}
