import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/password_entry.dart';
import '../repositories/password_repository.dart';

/// Use case for getting all passwords.
class GetAllPasswords {
  final PasswordRepository repository;

  GetAllPasswords(this.repository);

  Future<Either<Failure, List<PasswordEntry>>> call() {
    return repository.getAllPasswords();
  }
}
