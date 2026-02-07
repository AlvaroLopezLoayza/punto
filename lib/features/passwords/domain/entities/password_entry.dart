import 'package:equatable/equatable.dart';

/// Password entry entity.
/// Core business object for storing credentials.
class PasswordEntry extends Equatable {
  /// Unique identifier for the entry.
  final String id;

  /// Title of the entry (e.g., "Gmail", "Netflix").
  final String title;

  /// Optional description for additional context.
  final String? description;

  /// The actual password (stored encrypted in data layer).
  final String password;

  /// When the entry was created.
  final DateTime createdAt;

  /// When the entry was last updated.
  final DateTime updatedAt;

  const PasswordEntry({
    required this.id,
    required this.title,
    this.description,
    required this.password,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create a copy with optional new values.
  PasswordEntry copyWith({
    String? id,
    String? title,
    String? description,
    String? password,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PasswordEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      password: password ?? this.password,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [id, title, description, password, createdAt, updatedAt];
}
