import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/password_repository.dart';

/// Use case for deleting a password.
class DeletePassword {
  final PasswordRepository repository;

  DeletePassword(this.repository);

  Future<Either<Failure, void>> call(String id) {
    return repository.deletePassword(id);
  }
}
