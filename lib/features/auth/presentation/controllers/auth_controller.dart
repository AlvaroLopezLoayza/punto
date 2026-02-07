import 'package:get/get.dart';
import '../../../../core/constants/strings_es.dart';
import '../../domain/entities/auth_entity.dart';
import '../../domain/repositories/auth_repository.dart';

/// Controller for authentication flow.
class AuthController extends GetxController {
  final AuthRepository _authRepository;

  AuthController({required AuthRepository authRepository})
      : _authRepository = authRepository;

  // Observable state
  final _isAuthenticated = false.obs;
  final _isLoading = false.obs;
  final _errorMessage = Rxn<String>();
  final _authSettings = Rxn<AuthSettings>();
  final _isSettingUpPin = false.obs;
  final _pinSetupStep = 0.obs; // 0: enter, 1: confirm
  final _tempPin = ''.obs;

  // Getters
  bool get isAuthenticated => _isAuthenticated.value;
  bool get isLoading => _isLoading.value;
  String? get errorMessage => _errorMessage.value;
  AuthSettings? get authSettings => _authSettings.value;
  bool get isSettingUpPin => _isSettingUpPin.value;
  int get pinSetupStep => _pinSetupStep.value;

  bool get hasBiometric =>
      _authSettings.value?.availableMethod != AuthMethod.none;
  bool get hasPin => _authSettings.value?.pinEnabled ?? false;
  bool get needsPinSetup => !hasPin && !hasBiometric;

  @override
  void onInit() {
    super.onInit();
    _loadAuthSettings();
  }

  /// Load authentication settings.
  Future<void> _loadAuthSettings() async {
    final result = await _authRepository.getAuthSettings();
    result.fold(
      (failure) => _errorMessage.value = failure.message,
      (settings) => _authSettings.value = settings,
    );
  }

  /// Authenticate with biometrics.
  Future<void> authenticateWithBiometric() async {
    _isLoading.value = true;
    _errorMessage.value = null;

    final result = await _authRepository.authenticateWithBiometric();

    result.fold(
      (failure) {
        _errorMessage.value = failure.message;
        _isLoading.value = false;
      },
      (status) {
        _isLoading.value = false;
        switch (status) {
          case AuthStatus.authenticated:
            _isAuthenticated.value = true;
            break;
          case AuthStatus.cancelled:
            // User cancelled, don't show error
            break;
          case AuthStatus.lockedOut:
            _errorMessage.value = StringsEs.authLockedOut;
            break;
          case AuthStatus.failed:
            _errorMessage.value = StringsEs.authFailed;
            break;
          case AuthStatus.notConfigured:
            _startPinSetup();
            break;
        }
      },
    );
  }

  /// Start PIN setup flow.
  void _startPinSetup() {
    _isSettingUpPin.value = true;
    _pinSetupStep.value = 0;
    _tempPin.value = '';
  }

  /// Switch to PIN entry.
  void switchToPin() {
    if (!hasPin) {
      _startPinSetup();
    }
  }

  /// Verify entered PIN.
  Future<void> verifyPin(String pin) async {
    if (_isSettingUpPin.value) {
      await _handlePinSetup(pin);
      return;
    }

    _isLoading.value = true;
    _errorMessage.value = null;

    final result = await _authRepository.verifyPin(pin);

    result.fold(
      (failure) {
        _errorMessage.value = failure.message;
        _isLoading.value = false;
      },
      (status) {
        _isLoading.value = false;
        switch (status) {
          case AuthStatus.authenticated:
            _isAuthenticated.value = true;
            break;
          case AuthStatus.failed:
            _errorMessage.value = StringsEs.authIncorrectPin;
            break;
          case AuthStatus.notConfigured:
            _startPinSetup();
            break;
          default:
            break;
        }
      },
    );
  }

  /// Handle PIN setup flow.
  Future<void> _handlePinSetup(String pin) async {
    if (_pinSetupStep.value == 0) {
      // First entry - save temp and ask for confirmation
      _tempPin.value = pin;
      _pinSetupStep.value = 1;
      _errorMessage.value = null;
    } else {
      // Confirmation - verify match
      if (pin != _tempPin.value) {
        _errorMessage.value = StringsEs.authPinMismatch;
        _pinSetupStep.value = 0;
        _tempPin.value = '';
        return;
      }

      // Save PIN
      _isLoading.value = true;
      final result = await _authRepository.setupPin(pin);

      result.fold(
        (failure) {
          _errorMessage.value = failure.message;
          _isLoading.value = false;
        },
        (_) {
          _isLoading.value = false;
          _isSettingUpPin.value = false;
          _isAuthenticated.value = true;
          _loadAuthSettings(); // Refresh settings
        },
      );
    }
  }

  /// Get the title for PIN dialog.
  String get pinDialogTitle {
    if (_isSettingUpPin.value) {
      return _pinSetupStep.value == 0
          ? StringsEs.authSetupPinTitle
          : StringsEs.authConfirmPinTitle;
    }
    return StringsEs.authPinTitle;
  }

  /// Clear error message.
  void clearError() {
    _errorMessage.value = null;
  }

  /// Lock the app (for auto-lock on background).
  void lock() {
    _isAuthenticated.value = false;
  }
}
