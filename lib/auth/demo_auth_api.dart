import 'dart:math';

import 'package:dio/dio.dart';

import '../core/api_exceptions.dart';
import '../models/app_user.dart';
import '../models/role.dart';
import 'auth_api.dart';

/// Локальный auth для GitHub Pages (без HTTP API).
class DemoAuthApi extends AuthApi {
  DemoAuthApi() : super(Dio());

  static final _users = <_DemoUser>[
    _DemoUser(
      id: 1,
      username: 'admin',
      password: 'Admin123!',
      displayName: 'Админ Каталога',
      role: Role.admin,
    ),
    _DemoUser(
      id: 2,
      username: 'staff',
      password: 'Staff123!',
      displayName: 'Кладовщик',
      role: Role.staff,
    ),
    _DemoUser(
      id: 3,
      username: 'member',
      password: 'Member123!',
      displayName: 'Участник',
      role: Role.member,
    ),
  ];

  static var _nextId = 4;
  String? _lastAccessToken;

  String _accessTokenFor(int userId) =>
      'demo_access_${userId}_${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(99999)}';

  String _refreshTokenFor(int userId) =>
      'demo_refresh_${userId}_${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(99999)}';

  int? _userIdFromToken(String? token) {
    if (token == null || token.isEmpty) return null;
    final parts = token.split('_');
    if (parts.length < 3) return null;
    if (parts[0] != 'demo') return null;
    return int.tryParse(parts[2]);
  }

  _DemoUser? _findById(int id) {
    for (final u in _users) {
      if (u.id == id) return u;
    }
    return null;
  }

  AuthSession _sessionFor(_DemoUser user) {
    final access = _accessTokenFor(user.id);
    final refresh = _refreshTokenFor(user.id);
    _lastAccessToken = access;
    return AuthSession(
      tokens: AuthTokens(accessToken: access, refreshToken: refresh),
      user: user.toAppUser(),
    );
  }

  @override
  Future<AuthSession> login({
    required String username,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    _DemoUser? user;
    for (final u in _users) {
      if (u.username.toLowerCase() == username.trim().toLowerCase() &&
          u.password == password) {
        user = u;
        break;
      }
    }
    if (user == null) {
      throw const UnauthorizedException('Неверный логин или пароль');
    }
    return _sessionFor(user);
  }

  @override
  Future<AuthSession> register({
    required String username,
    required String password,
    String? displayName,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    final name = username.trim();
    if (name.length < 3) {
      throw const ValidationException(
        message: 'Логин слишком короткий',
        errors: {'username': 'Минимум 3 символа'},
      );
    }
    if (_users.any((u) => u.username.toLowerCase() == name.toLowerCase())) {
      throw const ValidationException(
        message: 'Логин занят',
        errors: {'username': 'Такой логин уже существует'},
      );
    }
    final user = _DemoUser(
      id: _nextId++,
      username: name,
      password: password,
      displayName: (displayName == null || displayName.trim().isEmpty)
          ? name
          : displayName.trim(),
      role: Role.member,
    );
    _users.add(user);
    return _sessionFor(user);
  }

  @override
  Future<AuthTokens> refresh({required String refreshToken}) async {
    final id = _userIdFromToken(refreshToken);
    if (id == null || !refreshToken.startsWith('demo_refresh_')) {
      throw const UnauthorizedException('Сессия истекла');
    }
    final user = _findById(id);
    if (user == null) {
      throw const UnauthorizedException('Сессия истекла');
    }
    final session = _sessionFor(user);
    return session.tokens;
  }

  @override
  Future<AppUser> me() async {
    final id = _userIdFromToken(_lastAccessToken);
    if (id == null) {
      // После перезагрузки страницы токен есть в AuthNotifier, но не здесь.
      // AuthNotifier при ошибке оставит кэш пользователя — этого достаточно.
      throw const UnauthorizedException();
    }
    final user = _findById(id);
    if (user == null) throw const UnauthorizedException();
    return user.toAppUser();
  }

  /// Подхватить access-токен после restore из SharedPreferences.
  void bindAccessToken(String? token) {
    if (token != null && token.startsWith('demo_access_')) {
      _lastAccessToken = token;
    }
  }

  @override
  Future<List<AppUser>> listUsers() async {
    return _users.map((u) => u.toAppUser()).toList(growable: false);
  }

  @override
  Future<AppUser> updateUserRole({
    required int userId,
    required Role role,
  }) async {
    final idx = _users.indexWhere((u) => u.id == userId);
    if (idx < 0) throw const NotFoundException();
    _users[idx] = _users[idx].copyWith(role: role);
    return _users[idx].toAppUser();
  }

  @override
  Future<AdminStats> fetchStats() async {
    return AdminStats(
      users: _users.length,
      games: 12,
      members: 8,
      publishers: 5,
    );
  }
}

class _DemoUser {
  final int id;
  final String username;
  final String password;
  final String displayName;
  final Role role;

  const _DemoUser({
    required this.id,
    required this.username,
    required this.password,
    required this.displayName,
    required this.role,
  });

  _DemoUser copyWith({Role? role}) {
    return _DemoUser(
      id: id,
      username: username,
      password: password,
      displayName: displayName,
      role: role ?? this.role,
    );
  }

  AppUser toAppUser() =>
      AppUser(id: id, username: username, displayName: displayName, role: role);
}
