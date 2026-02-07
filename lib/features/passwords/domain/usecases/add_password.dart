import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/password_entry.dart';
import '../repositories/password_repository.dart';

/// Use case for adding a new password.
class AddPassword {
  final PasswordRepository repository;

  AddPassword(this.repository);

  Future<Either<Failure, PasswordEntry>> call(PasswordEntry entry) {
    return repository.addPassword(entry);
  }
}
