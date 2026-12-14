import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../services/auth_service.dart';

/// Status login yang dipakai seluruh aplikasi.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._service);

  final AuthService _service;

  User? user;
  bool isLoading = true;

  Future<void> loadSession() async {
    try {
      user = await _service.loadSession();
    } catch (_) {
      user = null;
    }
    isLoading = false;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    await _setUser(await _service.login(email, password));
  }

  Future<void> register(String name, String email, String password) async {
    await _setUser(await _service.register(name, email, password));
  }

  Future<void> logout() async {
    await _service.clearSession();
    user = null;
    notifyListeners();
  }

  Future<void> _setUser(User newUser) async {
    await _service.saveSession(newUser);
    user = newUser;
    notifyListeners();
  }
}
