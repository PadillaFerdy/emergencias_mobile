// ============================================================
// lib/core/services/storage_service.dart
// Servicio de almacenamiento local (tokens, preferencias)
// ============================================================

import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static late SharedPreferences _prefs;

  static Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Keys for storage
  static const String _tokenKey = 'auth_token';
  static const String _userIdKey = 'user_id';
  static const String _userNameKey = 'user_name';
  static const String _userEmailKey = 'user_email';
  static const String _userRolKey = 'user_rol';
  static const String _vehiculosKey = 'vehiculos';

  // Token methods
  Future<void> saveToken(String token) async {
    await _prefs.setString(_tokenKey, token);
  }

  Future<String?> getToken() async {
    return _prefs.getString(_tokenKey);
  }

  Future<void> clearToken() async {
    await _prefs.remove(_tokenKey);
  }

  // User data methods
  Future<void> saveUserData({
    required int userId,
    required String nombre,
    required String email,
    required String rol,
  }) async {
    await _prefs.setInt(_userIdKey, userId);
    await _prefs.setString(_userNameKey, nombre);
    await _prefs.setString(_userEmailKey, email);
    await _prefs.setString(_userRolKey, rol);
  }

  Future<int?> getUserId() async {
    return _prefs.getInt(_userIdKey);
  }

  Future<String?> getUserName() async {
    return _prefs.getString(_userNameKey);
  }

  Future<String?> getUserEmail() async {
    return _prefs.getString(_userEmailKey);
  }

  Future<String?> getUserRol() async {
    return _prefs.getString(_userRolKey);
  }

  // Clear all data
  Future<void> clearAll() async {
    await _prefs.clear();
  }

  // Check if logged in
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
