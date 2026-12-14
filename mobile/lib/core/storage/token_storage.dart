import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_profile.dart';

class TokenStorage {
  TokenStorage(this._secure, this._prefs);

  final FlutterSecureStorage _secure;
  final SharedPreferences _prefs;

  static const _access = 'access_token';
  static const _refresh = 'refresh_token';
  static const _user = 'cached_user';

  Future<String?> readAccess() => _secure.read(key: _access);

  Future<String?> readRefresh() => _secure.read(key: _refresh);

  Future<UserProfile?> readUser() async {
    final raw = _prefs.getString(_user);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return null;
    return UserProfile.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<void> saveSession(AuthSession session) async {
    await _secure.write(key: _access, value: session.accessToken);
    await _secure.write(key: _refresh, value: session.refreshToken);
    await saveUser(session.user);
  }

  Future<void> saveUser(UserProfile user) {
    return _prefs.setString(_user, jsonEncode(user.toJson()));
  }

  Future<void> clear() async {
    await _secure.delete(key: _access);
    await _secure.delete(key: _refresh);
    await _prefs.remove(_user);
  }
}
