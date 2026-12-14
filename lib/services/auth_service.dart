import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';
import 'api_client.dart';

/// Komunikasi dengan API PHP dan penyimpanan sesi login di HP.
class AuthService {
  static const _sessionKey = 'user';

  Future<User> login(String email, String password) {
    return _post('login.php', {'email': email, 'password': password});
  }

  Future<User> register(String name, String email, String password) {
    return _post('register.php', {'name': name, 'email': email, 'password': password});
  }

  Future<User> _post(String file, Map<String, String> body) async {
    final data = await apiRequest('POST', file, body: body);
    return User.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<User?> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(_sessionKey);
    if (text == null) return null;
    return User.fromJson(jsonDecode(text) as Map<String, dynamic>);
  }

  Future<void> saveSession(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, jsonEncode(user.toJson()));
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}
