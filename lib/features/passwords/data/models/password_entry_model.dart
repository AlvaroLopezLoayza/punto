import 'dart:convert';
import '../../domain/entities/password_entry.dart';

/// Data model for PasswordEntry.
/// Handles JSON serialization for secure storage.
class PasswordEntryModel extends PasswordEntry {
  const PasswordEntryModel({
    required super.id,
    required super.title,
    super.description,
    required super.password,
    required super.createdAt,
    required super.updatedAt,
  });

  /// Create from domain entity.
  factory PasswordEntryModel.fromEntity(PasswordEntry entity) {
    return PasswordEntryModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      password: entity.password,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  /// Create from JSON map.
  factory PasswordEntryModel.fromJson(Map<String, dynamic> json) {
    return PasswordEntryModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      password: json['password'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  /// Create from JSON string.
  factory PasswordEntryModel.fromJsonString(String jsonString) {
    return PasswordEntryModel.fromJson(
      jsonDecode(jsonString) as Map<String, dynamic>,
    );
  }

  /// Convert to JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'password': password,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Convert to JSON string.
  String toJsonString() {
    return jsonEncode(toJson());
  }

  /// Convert to domain entity.
  PasswordEntry toEntity() {
    return PasswordEntry(
      id: id,
      title: title,
      description: description,
      password: password,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
