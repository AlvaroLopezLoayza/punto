import 'package:shared_preferences/shared_preferences.dart';

/// Repository for user settings (name, preferences, etc.)
class UserSettingsRepository {
  final SharedPreferences _prefs;

  static const String _userNameKey = 'user_name';

  UserSettingsRepository(this._prefs);

  /// Get the user's name
  Future<String?> getUserName() async {
    return _prefs.getString(_userNameKey);
  }

  /// Save the user's name
  Future<void> saveUserName(String name) async {
    await _prefs.setString(_userNameKey, name);
  }

  /// Check if user name is set
  Future<bool> hasUserName() async {
    final name = await getUserName();
    return name != null && name.isNotEmpty;
  }
}
