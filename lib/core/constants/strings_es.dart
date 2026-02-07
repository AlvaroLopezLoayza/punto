// Spanish strings for the entire application.
// All UI text is defined here for easy maintenance.

class StringsEs {
  StringsEs._();

  // App
  static const String appName = 'Punto';
  static const String appTagline = 'Tu jardín de contraseñas seguras';

  // Authentication
  static const String authTitle = 'Bienvenido';
  static const String authSubtitle = 'Toca para desbloquear';
  static const String authUsePin = 'Usar PIN';
  static const String authBiometricPrompt = 'Verifica tu identidad';
  static const String authPinTitle = 'Ingresa tu PIN';
  static const String authPinHint = 'PIN de 4 dígitos';
  static const String authSetupPinTitle = 'Configura tu PIN';
  static const String authConfirmPinTitle = 'Confirma tu PIN';
  static const String authBiometricNotAvailable =
      'Tu dispositivo no soporta autenticación biométrica';
  static const String authFailed = 'No se pudo verificar tu identidad';
  static const String authCancelled = 'Autenticación cancelada';
  static const String authLockedOut =
      'Demasiados intentos fallidos. Intenta más tarde';
  static const String authIncorrectPin = 'PIN incorrecto';
  static const String authPinMismatch = 'Los PIN no coinciden';

  // Password List
  static const String passwordListTitle = 'Mis Contraseñas';
  static const String passwordListEmpty = 'Tu jardín está vacío';
  static const String passwordListEmptyHint =
      'Toca el botón + para agregar tu primera contraseña';
  static const String passwordSearchHint = 'Buscar contraseñas...';

  // Password Card
  static const String passwordCopied = 'Contraseña copiada';
  static const String passwordCopiedHint = 'Se borrará del portapapeles en 30s';
  static const String passwordShow = 'Mostrar';
  static const String passwordHide = 'Ocultar';
  static const String passwordCopy = 'Copiar';
  static const String passwordEdit = 'Editar';
  static const String passwordDelete = 'Eliminar';

  // Add/Edit Password
  static const String addPasswordTitle = 'Nueva Contraseña';
  static const String editPasswordTitle = 'Editar Contraseña';
  static const String passwordFieldTitle = 'Título';
  static const String passwordFieldTitleHint = 'ej. Gmail, Netflix';
  static const String passwordFieldDescription = 'Descripción (opcional)';
  static const String passwordFieldDescriptionHint = 'ej. Cuenta personal';
  static const String passwordFieldPassword = 'Contraseña';
  static const String passwordFieldPasswordHint = 'Tu contraseña segura';
  static const String passwordGenerate = 'Generar';
  static const String passwordSave = 'Guardar';
  static const String passwordCancel = 'Cancelar';

  // Validation
  static const String validationRequired = 'Este campo es obligatorio';
  static const String validationTitleRequired = 'El título es obligatorio';
  static const String validationPasswordRequired =
      'La contraseña es obligatoria';
  static const String validationPasswordTooShort =
      'La contraseña es muy corta';

  // Dialogs
  static const String deleteConfirmTitle = '¿Eliminar contraseña?';
  static const String deleteConfirmMessage =
      'Esta acción no se puede deshacer';
  static const String deleteConfirmYes = 'Eliminar';
  static const String deleteConfirmNo = 'Cancelar';

  // Errors
  static const String errorGeneric = 'Algo salió mal. Intenta de nuevo';
  static const String errorStorage = 'Error al guardar. Intenta de nuevo';
  static const String errorLoad = 'Error al cargar datos';

  // Success
  static const String successSaved = '¡Guardado!';
  static const String successDeleted = 'Eliminado';
  static const String successUpdated = 'Actualizado';

  // Settings
  static const String settingsTitle = 'Configuración';
  static const String settingsUserSection = 'Perfil de Usuario';
  static const String settingsNameLabel = 'Tu nombre';
  static const String settingsNameHint = 'ej. María';
  static const String settingsNameEmpty = 'Por favor ingresa tu nombre';
  static const String settingsSave = 'Guardar Cambios';
  
  // Backup Strings
  static const String backupTitle = 'Copia de seguridad';
  static const String backupExport = 'Exportar respaldo';
  static const String backupImport = 'Restaurar respaldo';
  static const String backupExportSuccess = 'Respaldo guardado correctamente';
  static const String backupImportSuccess = 'Datos restaurados correctamente';
  static const String backupPasswordTitle = 'Proteger respaldo';
  static const String backupPasswordDesc = 'Ingresa una contraseña segura para encriptar tu archivo de respaldo.';
  static const String backupPasswordLabel = 'Contraseña del respaldo';
  static const String backupPasswordConfirm = 'Confirmar contraseña';
  static const String backupPasswordMismatch = 'Las contraseñas no coinciden';
  static const String backupPasswordEmpty = 'La contraseña es requerida';
  static const String backupPasswordHint = 'Mínimo 8 caracteres';
  static const String backupDecryptTitle = 'Desencriptar respaldo';
  static const String backupDecryptDesc = 'Ingresa la contraseña del archivo de respaldo para restaurar tus datos.';
  static const String backupConfirmImport = 'Al restaurar se reemplazarán los datos actuales. ¿Deseas continuar?';
  static const String backupBiometricReason = 'Autenticación requerida para respaldo';
  static const String settingsNameUpdated = '¡Nombre actualizado!';
}
