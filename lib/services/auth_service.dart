import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';
import 'database_service.dart';

/// Kesalahan yang pesannya boleh ditampilkan ke pengguna.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Login, register, dan penyimpanan sesi agar tidak perlu login ulang.
class AuthService {
  AuthService(this._database);

  static const _sessionKey = 'user_id';
  final DatabaseService _database;

  Future<User> login(String email, String password) async {
    final user = await _database.findUser(email.toLowerCase(), password);
    if (user == null) throw const AuthException('Email atau password salah');
    return user;
  }

  Future<User> register(String name, String email, String password) async {
    final user = await _database.createUser(name, email.toLowerCase(), password);
    if (user == null) throw const AuthException('Email sudah terdaftar');
    return user;
  }

  Future<User?> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(_sessionKey);
    return id == null ? null : _database.userById(id);
  }

  Future<void> saveSession(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_sessionKey, user.id);
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}
