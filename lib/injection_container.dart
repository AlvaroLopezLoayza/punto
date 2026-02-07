import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Auth feature
import 'features/auth/data/datasources/auth_local_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/presentation/controllers/auth_controller.dart';

// Passwords feature
import 'features/passwords/data/datasources/password_local_datasource.dart';
import 'features/passwords/data/repositories/password_repository_impl.dart';
import 'features/passwords/domain/repositories/password_repository.dart';
import 'features/passwords/domain/usecases/add_password.dart';
import 'features/passwords/domain/usecases/delete_password.dart';
import 'features/passwords/domain/usecases/get_all_passwords.dart';
import 'features/passwords/domain/usecases/search_passwords.dart';
import 'features/passwords/domain/usecases/update_password.dart';
import 'features/passwords/presentation/controllers/password_controller.dart';

// Core
import 'core/data/user_settings_repository.dart';
import 'core/services/backup_service.dart';
import 'features/settings/presentation/controllers/user_settings_controller.dart';

/// Dependency injection configuration.
/// Uses GetX for service locator pattern.
class DependencyInjection {
  static Future<void> init() async {
    // ========== Auth Feature ==========

    // Data sources
    Get.lazyPut<AuthLocalDataSource>(
      () => LocalAuthDataSource(),
      fenix: true,
    );

    // Repositories
    Get.lazyPut<AuthRepository>(
      () => AuthRepositoryImpl(dataSource: Get.find<AuthLocalDataSource>()),
      fenix: true,
    );

    // Controllers
    Get.lazyPut<AuthController>(
      () => AuthController(authRepository: Get.find<AuthRepository>()),
      fenix: true,
    );

    // Services
    Get.lazyPut(() => BackupService(), fenix: true);

    // ========== User Settings ==========
    final sharedPreferences = await SharedPreferences.getInstance();
    Get.put(sharedPreferences, permanent: true);

    Get.lazyPut(
      () => UserSettingsRepository(Get.find<SharedPreferences>()),
      fenix: true,
    );

    // Settings controller
    Get.lazyPut(
      () => UserSettingsController(
        settingsRepository: Get.find<UserSettingsRepository>(),
        backupService: Get.find<BackupService>(),
        passwordRepository: Get.find<PasswordRepository>(),
        authLocalDataSource: Get.find<AuthLocalDataSource>(),
      ),
      fenix: true,
    );

    // ========== Passwords Feature ==========

    // Data sources
    Get.lazyPut<PasswordLocalDataSource>(
      () => SecureStoragePasswordDataSource(),
      fenix: true,
    );

    // Repositories
    Get.lazyPut<PasswordRepository>(
      () => PasswordRepositoryImpl(dataSource: Get.find<PasswordLocalDataSource>()),
      fenix: true,
    );

    // Use cases
    Get.lazyPut(() => GetAllPasswords(Get.find<PasswordRepository>()));
    Get.lazyPut(() => AddPassword(Get.find<PasswordRepository>()));
    Get.lazyPut(() => UpdatePassword(Get.find<PasswordRepository>()));
    Get.lazyPut(() => DeletePassword(Get.find<PasswordRepository>()));
    Get.lazyPut(() => SearchPasswords(Get.find<PasswordRepository>()));

    // Controllers
    Get.lazyPut<PasswordController>(
      () => PasswordController(
        getAllPasswords: Get.find<GetAllPasswords>(),
        addPassword: Get.find<AddPassword>(),
        updatePassword: Get.find<UpdatePassword>(),
        deletePassword: Get.find<DeletePassword>(),
        searchPasswords: Get.find<SearchPasswords>(),
      ),
      fenix: true,
    );
  }
}
