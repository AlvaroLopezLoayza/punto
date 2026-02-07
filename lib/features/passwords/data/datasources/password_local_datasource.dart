import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/error/exceptions.dart';
import '../models/password_entry_model.dart';

/// Data source interface for password storage.
abstract class PasswordLocalDataSource {
  /// Get all stored passwords.
  Future<List<PasswordEntryModel>> getAllPasswords();

  /// Get a single password by ID.
  Future<PasswordEntryModel?> getPasswordById(String id);

  /// Save a password entry.
  Future<void> savePassword(PasswordEntryModel entry);

  /// Delete a password entry.
  Future<void> deletePassword(String id);

  /// Check if a password exists.
  Future<bool> passwordExists(String id);
}

/// Implementation using flutter_secure_storage.
class SecureStoragePasswordDataSource implements PasswordLocalDataSource {
  final FlutterSecureStorage _storage;

  // Key prefix for password entries
  static const String _keyPrefix = 'pwd_';
  // Key for storing the list of all password IDs
  static const String _indexKey = 'pwd_index';

  SecureStoragePasswordDataSource({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  /// Get Android-specific options for encrypted shared preferences.
  AndroidOptions get _androidOptions => const AndroidOptions(
        encryptedSharedPreferences: true,
      );

  /// Get iOS-specific options.
  IOSOptions get _iosOptions => const IOSOptions(
        accessibility: KeychainAccessibility.first_unlock_this_device,
      );

  @override
  Future<List<PasswordEntryModel>> getAllPasswords() async {
    try {
      final indexJson = await _storage.read(
        key: _indexKey,
        aOptions: _androidOptions,
        iOptions: _iosOptions,
      );

      if (indexJson == null || indexJson.isEmpty) {
        return [];
      }

      final List<String> ids = List<String>.from(jsonDecode(indexJson));
      final List<PasswordEntryModel> passwords = [];

      for (final id in ids) {
        final entry = await getPasswordById(id);
        if (entry != null) {
          passwords.add(entry);
        }
      }

      // Sort by updatedAt descending (most recent first)
      passwords.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

      return passwords;
    } catch (e) {
      throw StorageException(
        message: 'Error al cargar las contraseñas',
        originalError: e,
      );
    }
  }

  @override
  Future<PasswordEntryModel?> getPasswordById(String id) async {
    try {
      final json = await _storage.read(
        key: '$_keyPrefix$id',
        aOptions: _androidOptions,
        iOptions: _iosOptions,
      );

      if (json == null) {
        return null;
      }

      return PasswordEntryModel.fromJsonString(json);
    } catch (e) {
      throw StorageException(
        message: 'Error al leer la contraseña',
        originalError: e,
      );
    }
  }

  @override
  Future<void> savePassword(PasswordEntryModel entry) async {
    try {
      // Save the password entry
      await _storage.write(
        key: '$_keyPrefix${entry.id}',
        value: entry.toJsonString(),
        aOptions: _androidOptions,
        iOptions: _iosOptions,
      );

      // Update the index
      await _addToIndex(entry.id);
    } catch (e) {
      throw StorageException(
        message: 'Error al guardar la contraseña',
        originalError: e,
      );
    }
  }

  @override
  Future<void> deletePassword(String id) async {
    try {
      // Delete the password entry
      await _storage.delete(
        key: '$_keyPrefix$id',
        aOptions: _androidOptions,
        iOptions: _iosOptions,
      );

      // Remove from index
      await _removeFromIndex(id);
    } catch (e) {
      throw StorageException(
        message: 'Error al eliminar la contraseña',
        originalError: e,
      );
    }
  }

  @override
  Future<bool> passwordExists(String id) async {
    try {
      final exists = await _storage.containsKey(
        key: '$_keyPrefix$id',
        aOptions: _androidOptions,
        iOptions: _iosOptions,
      );
      return exists;
    } catch (e) {
      return false;
    }
  }

  /// Add an ID to the index.
  Future<void> _addToIndex(String id) async {
    final indexJson = await _storage.read(
      key: _indexKey,
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );

    List<String> ids = [];
    if (indexJson != null && indexJson.isNotEmpty) {
      ids = List<String>.from(jsonDecode(indexJson));
    }

    if (!ids.contains(id)) {
      ids.add(id);
      await _storage.write(
        key: _indexKey,
        value: jsonEncode(ids),
        aOptions: _androidOptions,
        iOptions: _iosOptions,
      );
    }
  }

  /// Remove an ID from the index.
  Future<void> _removeFromIndex(String id) async {
    final indexJson = await _storage.read(
      key: _indexKey,
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );

    if (indexJson == null || indexJson.isEmpty) {
      return;
    }

    final List<String> ids = List<String>.from(jsonDecode(indexJson));
    ids.remove(id);

    await _storage.write(
      key: _indexKey,
      value: jsonEncode(ids),
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );
  }
}
