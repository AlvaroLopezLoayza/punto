import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/password_entry.dart';
import '../../domain/repositories/password_repository.dart';
import '../datasources/password_local_datasource.dart';
import '../models/password_entry_model.dart';

/// Implementation of PasswordRepository using secure storage.
class PasswordRepositoryImpl implements PasswordRepository {
  final PasswordLocalDataSource dataSource;
  final Uuid _uuid;

  PasswordRepositoryImpl({
    required this.dataSource,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  @override
  Future<Either<Failure, List<PasswordEntry>>> getAllPasswords() async {
    try {
      final models = await dataSource.getAllPasswords();
      final entries = models.map((m) => m.toEntity()).toList();
      return Right(entries);
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(
        message: 'Error inesperado al cargar contraseñas',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<Failure, PasswordEntry>> getPasswordById(String id) async {
    try {
      final model = await dataSource.getPasswordById(id);
      if (model == null) {
        return Left(NotFoundFailure(message: 'Contraseña no encontrada'));
      }
      return Right(model.toEntity());
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(
        message: 'Error inesperado',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<Failure, PasswordEntry>> addPassword(PasswordEntry entry) async {
    try {
      final now = DateTime.now();
      final model = PasswordEntryModel(
        id: _uuid.v4(),
        title: entry.title,
        description: entry.description,
        password: entry.password,
        createdAt: now,
        updatedAt: now,
      );

      await dataSource.savePassword(model);
      return Right(model.toEntity());
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(
        message: 'Error al guardar la contraseña',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<Failure, PasswordEntry>> updatePassword(PasswordEntry entry) async {
    try {
      final exists = await dataSource.passwordExists(entry.id);
      if (!exists) {
        return Left(NotFoundFailure(message: 'Contraseña no encontrada'));
      }

      final model = PasswordEntryModel(
        id: entry.id,
        title: entry.title,
        description: entry.description,
        password: entry.password,
        createdAt: entry.createdAt,
        updatedAt: DateTime.now(),
      );

      await dataSource.savePassword(model);
      return Right(model.toEntity());
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(
        message: 'Error al actualizar la contraseña',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<Failure, void>> deletePassword(String id) async {
    try {
      await dataSource.deletePassword(id);
      return const Right(null);
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(
        message: 'Error al eliminar la contraseña',
        originalError: e,
      ));
    }
  }

  @override
  Future<Either<Failure, List<PasswordEntry>>> searchPasswords(String query) async {
    try {
      final allPasswords = await dataSource.getAllPasswords();
      final searchQuery = query.toLowerCase().trim();

      if (searchQuery.isEmpty) {
        return Right(allPasswords.map((m) => m.toEntity()).toList());
      }

      final filtered = allPasswords.where((entry) {
        final titleMatch = entry.title.toLowerCase().contains(searchQuery);
        final descMatch = entry.description?.toLowerCase().contains(searchQuery) ?? false;
        return titleMatch || descMatch;
      }).toList();

      return Right(filtered.map((m) => m.toEntity()).toList());
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(
        message: 'Error al buscar contraseñas',
        originalError: e,
      ));
    }
  }
}
