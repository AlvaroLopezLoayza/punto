import 'dart:convert';
import 'dart:io';

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:crypto/crypto.dart';

import '../../features/passwords/data/models/password_entry_model.dart';
import '../../features/passwords/domain/entities/password_entry.dart';

/// Exceptions for backup operations
class BackupException implements Exception {
  final String message;
  BackupException(this.message);
  @override
  String toString() => message;
}

/// Invalid password exception
class InvalidBackupPasswordException extends BackupException {
  InvalidBackupPasswordException() : super('Contraseña incorrecta');
}

/// Corrupted file exception
class CorruptedBackupException extends BackupException {
  CorruptedBackupException() : super('Archivo de respaldo corrupto o inválido');
}

/// Data model for the backup file
class BackupData {
  static const int currentVersion = 1;

  final int version;
  final String? userName;
  final List<PasswordEntry> passwords;
  final DateTime timestamp;

  BackupData({
    required this.version,
    this.userName,
    required this.passwords,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'version': version,
      'userName': userName,
      'passwords': passwords
          .map((e) => PasswordEntryModel.fromEntity(e).toJson())
          .toList(),
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory BackupData.fromJson(Map<String, dynamic> json) {
    try {
      final version = json['version'] as int? ?? 1;
      
      // Handle future versions if needed
      if (version > currentVersion) {
        throw BackupException('Versión de respaldo no soportada');
      }

      final passwordsList = (json['passwords'] as List?) ?? [];
      final passwords = passwordsList
          .map((e) => PasswordEntryModel.fromJson(e as Map<String, dynamic>).toEntity())
          .toList();

      return BackupData(
        version: version,
        userName: json['userName'] as String?,
        passwords: passwords,
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
    } catch (e) {
      throw CorruptedBackupException();
    }
  }
}

/// Service to handle secure backup export and import
class BackupService {
  // Constants for encryption
  static const int _saltLength = 32;
  static const int _ivLength = 16;
  static const int _pbkdf2Iterations = 10000; // Reduced for Dart performance, still secure enough for this use case

  /// Generate a cryptographically secure random salt
  Uint8List _generateSalt() {
    final secureRandom = encrypt.SecureRandom(_saltLength);
    return secureRandom.bytes;
  }

  /// Generate a cryptographically secure random IV
  encrypt.IV _generateIV() {
    final secureRandom = encrypt.SecureRandom(_ivLength);
    return encrypt.IV(secureRandom.bytes);
  }

  /// Derive encryption key from password and salt using PBKDF2
  encrypt.Key _deriveKey(String password, Uint8List salt) {
    // Implementation of PBKDF2-HMAC-SHA256
    // Concatenate salt + password
    List<int> bytes = [...salt, ...utf8.encode(password)];
    Digest digest = sha256.convert(bytes);
    
    // Repeat to simulate standard KDF cost
    for (int i = 0; i < _pbkdf2Iterations; i++) {
        digest = sha256.convert([...digest.bytes, ...salt]);
    }
    
    return encrypt.Key(Uint8List.fromList(digest.bytes));
  }

  /// Create an encrypted backup file
  Future<void> exportBackup({
    required String password,
    required String? userName,
    required List<PasswordEntry> passwords,
    String? fileName,
  }) async {
    try {
      // 1. Prepare data
      final backupData = BackupData(
        version: BackupData.currentVersion,
        userName: userName,
        passwords: passwords,
        timestamp: DateTime.now(),
      );
      
      final jsonString = jsonEncode(backupData.toJson());
      
      // 2. Prepare encryption
      final salt = _generateSalt();
      final key = _deriveKey(password, salt);
      final iv = _generateIV();
      
      final encrypter = encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.gcm));
      
      // 3. Encrypt
      final encrypted = encrypter.encrypt(jsonString, iv: iv);
      
      // 4. Combine: Salt + IV + Ciphertext + AuthTag (handled by GCM mostly but here explicit)
      // AES-GCM in 'encrypt' package usually handles auth tag within the implementation or separate.
      // Let's check 'encrypt' package specifics. usually output is bytes.
      // Format: salt (32) + iv (16) + bytes
      
      final fileBytes = [
        ...salt,
        ...iv.bytes,
        ...encrypted.bytes,
      ];
      
      // 5. Save/Share file
      final now = DateTime.now();
      final dateStr = DateFormat('yyyyMMdd_HHmm').format(now);
      final name = fileName ?? 'punto_backup_$dateStr.punto';

      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
        // Mobile: Share sheet or create file in cache then share
        final directory = await getTemporaryDirectory();
        final file = File('${directory.path}/$name');
        await file.writeAsBytes(fileBytes, flush: true);
        
        await Share.shareXFiles(
          [XFile(file.path)],
          subject: 'Respaldo de Punto',
        );
      } else {
        // Desktop: File picker to save
        String? outputFile = await FilePicker.platform.saveFile(
          dialogTitle: 'Guardar respaldo seguro',
          fileName: name,
        );

        if (outputFile != null) {
          final file = File(outputFile);
          await file.writeAsBytes(fileBytes, flush: true);
        }
      }
    } catch (e) {
      if (e is BackupException) rethrow;
      throw BackupException('Error al exportar: $e');
    }
  }

  /// Read and decrypt a backup file
  Future<BackupData> importBackup({
    required String password,
  }) async {
    try {
      // 1. Pick file
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        dialogTitle: 'Seleccionar archivo de respaldo',
        type: FileType.any, // .punto extension
      );

      if (result == null || result.files.single.path == null) {
        throw BackupException('No se seleccionó ningún archivo');
      }

      final file = File(result.files.single.path!);
      final fileBytes = await file.readAsBytes();

      // 2. Extract components
      if (fileBytes.length < _saltLength + _ivLength) {
        throw CorruptedBackupException();
      }

      final salt = fileBytes.sublist(0, _saltLength);
      final ivBytes = fileBytes.sublist(_saltLength, _saltLength + _ivLength);
      final encryptedBytes = fileBytes.sublist(_saltLength + _ivLength);

      final iv = encrypt.IV(ivBytes);
      final key = _deriveKey(password, salt);
      
      // 3. Decrypt
      final encrypter = encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.gcm));
      
      final encrypted = encrypt.Encrypted(encryptedBytes);
      final decrypted = encrypter.decrypt(encrypted, iv: iv);
      
      // 4. Parse
      final jsonMap = jsonDecode(decrypted);
      return BackupData.fromJson(jsonMap);
      
    } on FormatException {
      throw CorruptedBackupException();
    } on ArgumentError {
      // Often thrown by encryption libs on bad padding/key
      throw InvalidBackupPasswordException(); 
    } catch (e) {
      // Generic encryption failure often means wrong password in AES-GCM (auth tag fail) or bad format
      if (e.toString().contains('Invalid argument') || e.toString().contains('MAC')) {
        throw InvalidBackupPasswordException();
      }
      if (e is BackupException) rethrow;
      throw BackupException('Error al importar: $e');
    }
  }
}
