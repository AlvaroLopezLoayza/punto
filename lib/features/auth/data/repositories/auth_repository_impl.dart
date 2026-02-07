import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/auth_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';

/// Implementation of AuthRepository.
class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource dataSource;

  AuthRepositoryImpl({required this.dataSource});

  @override
  Future<Either<Failure, AuthMethod>> getAvailableBiometric() async {
    try {
      final method = await dataSource.getAvailableBiometric();
      return Right(method);
    } catch (e) {
      return Left(AuthenticationFailure(
        message: 'Error al verificar biométricos disponibles',
      ));
    }
  }

  @override
  Future<Either<Failure, AuthStatus>> authenticateWithBiometric() async {
    try {
      final success = await dataSource.authenticateWithBiometric(
        'Verifica tu identidad para acceder a tus contraseñas',
      );

      if (success) {
        return const Right(AuthStatus.authenticated);
      } else {
        return const Right(AuthStatus.failed);
      }
    } on AuthenticationException catch (e) {
      switch (e.type) {
        case AuthErrorType.userCancelled:
          return const Right(AuthStatus.cancelled);
        case AuthErrorType.lockedOut:
        case AuthErrorType.permanentlyLockedOut:
          return const Right(AuthStatus.lockedOut);
        default:
          return Left(AuthenticationFailure(message: e.message));
      }
    } catch (e) {
      return Left(AuthenticationFailure(
        message: 'Error de autenticación',
      ));
    }
  }

  @override
  Future<Either<Failure, bool>> isPinSetup() async {
    try {
      final isSetup = await dataSource.isPinSetup();
      return Right(isSetup);
    } catch (e) {
      return Left(AuthenticationFailure(
        message: 'Error al verificar el PIN',
      ));
    }
  }

  @override
  Future<Either<Failure, void>> setupPin(String pin) async {
    try {
      await dataSource.savePin(pin);
      return const Right(null);
    } on AuthenticationException catch (e) {
      return Left(AuthenticationFailure(message: e.message));
    } catch (e) {
      return Left(AuthenticationFailure(
        message: 'Error al configurar el PIN',
      ));
    }
  }

  @override
  Future<Either<Failure, AuthStatus>> verifyPin(String pin) async {
    try {
      final isValid = await dataSource.verifyPin(pin);

      if (isValid) {
        return const Right(AuthStatus.authenticated);
      } else {
        return const Right(AuthStatus.failed);
      }
    } on AuthenticationException catch (e) {
      if (e.type == AuthErrorType.pinNotSetup) {
        return const Right(AuthStatus.notConfigured);
      }
      return Left(AuthenticationFailure(message: e.message));
    } catch (e) {
      return Left(AuthenticationFailure(
        message: 'Error al verificar el PIN',
      ));
    }
  }

  @override
  Future<Either<Failure, AuthSettings>> getAuthSettings() async {
    try {
      final biometric = await dataSource.getAvailableBiometric();
      final pinSetup = await dataSource.isPinSetup();

      final settings = AuthSettings(
        biometricEnabled: biometric != AuthMethod.none,
        pinEnabled: pinSetup,
        availableMethod: biometric,
      );

      return Right(settings);
    } catch (e) {
      return Left(AuthenticationFailure(
        message: 'Error al cargar configuración',
      ));
    }
  }
}
