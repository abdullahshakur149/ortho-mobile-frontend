import 'package:shared_preferences/shared_preferences.dart';

class AppConfig {
  static String get apiUrl {
    try {
      return "http://192.168.100.159:3000";
    } catch (e) {
      return "https://orthoric-production.up.railway.app";
    }
  }

  static const String _tokenKey = 'auth_token';
  static const String _userIdKey = 'user_id';
  static const String _userNameKey = 'user_name';
  static const String _userRoleKey = 'user_role';

  static String? _token;
  static String? _userId;
  static String? _userName;
  static String? _userRole;

  static String get token => _token ?? '';
  static String? get userId => _userId;
  static String? get userName => _userName;
  static String? get userRole => _userRole;

  static Future<void> setUserData({
    required String token,
    required String userId,
    required String userName,
    required String role,
  }) async {
    _token = token;
    _userId = userId;
    _userName = userName;
    _userRole = role;

    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setString(_tokenKey, token),
      prefs.setString(_userIdKey, userId),
      prefs.setString(_userNameKey, userName),
      prefs.setString(_userRoleKey, role),
    ]);
  }

  static Future<void> clearUserData() async {
    _token = null;
    _userId = null;
    _userName = null;
    _userRole = null;

    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.remove(_tokenKey),
      prefs.remove(_userIdKey),
      prefs.remove(_userNameKey),
      prefs.remove(_userRoleKey),
    ]);
  }

  static Future<bool> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
    _userId = prefs.getString(_userIdKey);
    _userName = prefs.getString(_userNameKey);
    _userRole = prefs.getString(_userRoleKey);

    return isLoggedIn();
  }

  static bool isLoggedIn() {
    return _token != null &&
        _token!.isNotEmpty &&
        _userId != null &&
        _userName != null &&
        _userRole != null;
  }
}
