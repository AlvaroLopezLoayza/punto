import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/password_entry.dart';
import '../repositories/password_repository.dart';

/// Use case for searching passwords.
class SearchPasswords {
  final PasswordRepository repository;

  SearchPasswords(this.repository);

  Future<Either<Failure, List<PasswordEntry>>> call(String query) {
    return repository.searchPasswords(query);
  }
}
