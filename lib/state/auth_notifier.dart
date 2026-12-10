import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth/auth_api.dart';
import '../core/api_exceptions.dart';
import '../models/app_user.dart';
import '../models/role.dart';

class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this._prefs, this._api);

  static const accessTokenKey = 'auth_access_token';
  static const refreshTokenKey = 'auth_refresh_token';
  static const loginAtKey = 'auth_login_at';
  static const lastActivityAtKey = 'auth_last_activity_at';

  final SharedPreferences _prefs;
  final AuthApi _api;

  AppUser? _user;
  String? _accessToken;
  String? _refreshToken;
  bool _restoring = true;
  String? _lastError;

  AppUser? get user => _user;
  String? get accessToken => _accessToken;
  bool get restoring => _restoring;
  bool get isAuthenticated => _accessToken != null && _user != null;
  String? get lastError => _lastError;

  DateTime? get loginAt {
    final raw = _prefs.getString(loginAtKey);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  DateTime? get lastActivityAt {
    final raw = _prefs.getString(lastActivityAtKey);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  bool has(Role role) => _user?.has(role) ?? false;

  Future<void> restore() async {
    _restoring = true;
    notifyListeners();

    _accessToken = _prefs.getString(accessTokenKey);
    _refreshToken = _prefs.getString(refreshTokenKey);

    if (_accessToken == null || _refreshToken == null) {
      await _clearSession(persist: false);
      _restoring = false;
      notifyListeners();
      return;
    }

    try {
      _user = await _api.me();
      await touchActivity();
    } on UnauthorizedException {
      final ok = await refreshTokens();
      if (!ok) {
        await logout();
      }
    } on ApiException {
      await logout();
    } catch (_) {
      await logout();
    }

    _restoring = false;
    notifyListeners();
  }

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    _lastError = null;
    try {
      final session = await _api.login(
        username: username.trim(),
        password: password,
      );
      await _applySession(session);
      return true;
    } on UnauthorizedException {
      _lastError = 'Неверный логин или пароль';
      notifyListeners();
      return false;
    } on ApiException catch (e) {
      _lastError = e.toString();
      notifyListeners();
      return false;
    } catch (e) {
      _lastError = 'Не удалось войти: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String username,
    required String password,
    String? displayName,
  }) async {
    _lastError = null;
    try {
      final session = await _api.register(
        username: username.trim(),
        password: password,
        displayName: displayName,
      );
      await _applySession(session);
      return true;
    } on ValidationException catch (e) {
      final first = e.errors.values.where((v) => v.isNotEmpty).firstOrNull;
      _lastError = first ?? e.message;
      notifyListeners();
      return false;
    } on ApiException catch (e) {
      _lastError = e.toString();
      notifyListeners();
      return false;
    } catch (e) {
      _lastError = 'Не удалось зарегистрироваться: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> refreshTokens() async {
    final refresh = _refreshToken ?? _prefs.getString(refreshTokenKey);
    if (refresh == null || refresh.isEmpty) {
      return false;
    }
    try {
      final tokens = await _api.refresh(refreshToken: refresh);
      _accessToken = tokens.accessToken;
      _refreshToken = tokens.refreshToken;
      await _persistTokens();
      _user = await _api.me();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> logout() async {
    await _clearSession(persist: true);
    notifyListeners();
  }

  Future<void> touchActivity() async {
    final now = DateTime.now().toUtc().toIso8601String();
    await _prefs.setString(lastActivityAtKey, now);
    notifyListeners();
  }

  Future<void> reloadUser() async {
    if (!isAuthenticated) return;
    _user = await _api.me();
    notifyListeners();
  }

  Future<void> _applySession(AuthSession session) async {
    _accessToken = session.tokens.accessToken;
    _refreshToken = session.tokens.refreshToken;
    _user = session.user;
    final now = DateTime.now().toUtc().toIso8601String();
    await _prefs.setString(accessTokenKey, _accessToken!);
    await _prefs.setString(refreshTokenKey, _refreshToken!);
    await _prefs.setString(loginAtKey, now);
    await _prefs.setString(lastActivityAtKey, now);
    notifyListeners();
  }

  Future<void> _persistTokens() async {
    if (_accessToken != null) {
      await _prefs.setString(accessTokenKey, _accessToken!);
    }
    if (_refreshToken != null) {
      await _prefs.setString(refreshTokenKey, _refreshToken!);
    }
  }

  Future<void> _clearSession({required bool persist}) async {
    _user = null;
    _accessToken = null;
    _refreshToken = null;
    if (persist) {
      await _prefs.remove(accessTokenKey);
      await _prefs.remove(refreshTokenKey);
      await _prefs.remove(loginAtKey);
      await _prefs.remove(lastActivityAtKey);
    }
  }
}