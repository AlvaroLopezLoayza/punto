import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/strings_es.dart';
import '../../../../core/data/user_settings_repository.dart';
import '../../../../core/services/backup_service.dart';
import '../../../../core/theme/colors.dart';
import '../../../auth/data/datasources/auth_local_datasource.dart';
import '../../../passwords/domain/repositories/password_repository.dart';
import '../../../passwords/presentation/controllers/password_controller.dart';

/// Controller for user settings management.
class UserSettingsController extends GetxController {
  // Dependencies
  final UserSettingsRepository _settingsRepository;
  final BackupService _backupService;
  final PasswordRepository _passwordRepository;
  final AuthLocalDataSource _authLocalDataSource;

  UserSettingsController({
    required UserSettingsRepository settingsRepository,
    required BackupService backupService,
    required PasswordRepository passwordRepository,
    required AuthLocalDataSource authLocalDataSource,
  })  : _settingsRepository = settingsRepository,
        _backupService = backupService,
        _passwordRepository = passwordRepository,
        _authLocalDataSource = authLocalDataSource;

  // Observables
  final _userName = RxnString();
  final _isLoading = false.obs;
  final _isSaving = false.obs;

  // Getters
  String? get userName => _userName.value;
  bool get isLoading => _isLoading.value;
  bool get isSaving => _isSaving.value;

  @override
  void onInit() {
    super.onInit();
    loadUserName();
  }

  /// Load user name from storage
  Future<void> loadUserName() async {
    try {
      _isLoading.value = true;
      final name = await _settingsRepository.getUserName();
      _userName.value = name;
    } catch (e) {
      // Handle error silently or show a snackbar
      _userName.value = null;
    } finally {
      _isLoading.value = false;
    }
  }

  /// Update user name
  Future<bool> updateUserName(String newName) async {
    if (newName.trim().isEmpty) {
      return false;
    }

    try {
      _isSaving.value = true;
      await _settingsRepository.saveUserName(newName.trim());
      _userName.value = newName.trim();
      return true;
    } catch (e) {
      return false;
    } finally {
      _isSaving.value = false;
    }
  }

  /// Authenticate user before sensitive actions
  Future<bool> _authenticate() async {
    final canCheck = await _authLocalDataSource.canCheckBiometrics();
    if (!canCheck) return true; // Proceed if biometrics not available (or fallback to PIN if implemented)
    
    // Check if biometric authentication is possible or required
    // For now, if biometrics are available, we require them.
    // Ideally we should check user preference.
    
    return await _authLocalDataSource.authenticateWithBiometric(
      StringsEs.backupBiometricReason,
    );
  }

  /// Export backup
  Future<void> exportBackup(String password) async {
    try {
      _isLoading.value = true;
      
      // Authenticate first
      final authenticated = await _authenticate();
      if (!authenticated) {
        Get.snackbar(
          'Error',
          StringsEs.authFailed,
          backgroundColor: AppColors.error,
          colorText: Colors.white,
        );
        return;
      }
      
      // Get all passwords
      final result = await _passwordRepository.getAllPasswords();
      
      await result.fold(
        (failure) async {
          Get.snackbar(
            'Error',
            StringsEs.errorLoad,
            backgroundColor: AppColors.error,
            colorText: Colors.white,
          );
        },
        (passwords) async {
          if (passwords.isEmpty) {
            Get.snackbar(
              'Info',
              StringsEs.passwordListEmpty,
              backgroundColor: AppColors.warning,
              colorText: Colors.black,
            );
            return;
          }

          // Export
          await _backupService.exportBackup(
            password: password,
            userName: _userName.value,
            passwords: passwords,
          );

          Get.snackbar(
            'Éxito',
            StringsEs.backupExportSuccess,
            backgroundColor: AppColors.success,
            colorText: Colors.white,
          );
        },
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
    } finally {
      _isLoading.value = false;
    }
  }

  /// Import backup
  Future<void> importBackup(String password) async {
    try {
      _isLoading.value = true;
      
      // Authenticate first
      final authenticated = await _authenticate();
      if (!authenticated) {
        Get.snackbar(
          'Error',
          StringsEs.authFailed,
          backgroundColor: AppColors.error,
          colorText: Colors.white,
        );
        return;
      }
      
      // Import
      final backupData = await _backupService.importBackup(password: password);

      // Restore user name
      if (backupData.userName != null) {
        await updateUserName(backupData.userName!);
      }

      // Restore passwords
      // Depending on strategy: merge or replace. Usually replace or add new.
      // For simplicity/safety: add missing, update existing? Or confirm replace?
      // Since it's a restore, let's just add/update all from backup.
      

      for (final entry in backupData.passwords) {
        // Check if password exists
        final result = await _passwordRepository.getPasswordById(entry.id);
        
        await result.fold(
          (failure) async {
            // Not found or error -> try add
            await _passwordRepository.addPassword(entry);
          },
          (existingEntry) async {
            if (existingEntry == null) {
               await _passwordRepository.addPassword(entry);
            } else {
               await _passwordRepository.updatePassword(entry);
            }
          },
        );
      }

      Get.snackbar(
        'Éxito',
        StringsEs.backupImportSuccess,
        backgroundColor: AppColors.success,
        colorText: Colors.white,
      );
      
      // Refresh user name UI if needed
      loadUserName(); 

      // Refresh password list
      try {
        if (Get.isRegistered<PasswordController>()) {
          Get.find<PasswordController>().loadPasswords();
        }
      } catch (_) {
        // Ignore if controller not found
      }

    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
    } finally {
      _isLoading.value = false;
    }
  }
}
