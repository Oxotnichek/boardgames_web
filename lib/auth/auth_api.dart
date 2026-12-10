import 'package:dio/dio.dart';

import '../core/api_exceptions.dart';
import '../models/app_user.dart';
import '../models/role.dart';

class AuthTokens {
  final String accessToken;
  final String refreshToken;

  const AuthTokens({
    required this.accessToken,
    required this.refreshToken,
  });
}

class AuthSession {
  final AuthTokens tokens;
  final AppUser user;

  const AuthSession({required this.tokens, required this.user});
}

class AdminStats {
  final int users;
  final int games;
  final int members;
  final int publishers;

  const AdminStats({
    required this.users,
    required this.games,
    required this.members,
    required this.publishers,
  });

  factory AdminStats.fromJson(Map<String, dynamic> json) {
    int count(String key) => (json[key] as num?)?.toInt() ?? 0;
    return AdminStats(
      users: count('users'),
      games: count('games'),
      members: count('members'),
      publishers: count('publishers'),
    );
  }
}

class AuthApi {
  AuthApi(this._dio);

  final Dio _dio;

  Future<AuthSession> login({
    required String username,
    required String password,
  }) {
    return _authRequest(
      () => _dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {
          'username': username,
          'password': password,
        },
      ),
    );
  }

  Future<AuthSession> register({
    required String username,
    required String password,
    String? displayName,
  }) {
    return _authRequest(
      () => _dio.post<Map<String, dynamic>>(
        '/auth/register',
        data: {
          'username': username,
          'password': password,
          if (displayName != null && displayName.isNotEmpty)
            'displayName': displayName,
        },
      ),
    );
  }

  Future<AuthTokens> refresh({required String refreshToken}) {
    return guard(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException('Пустой ответ refresh');
      }
      return _tokensFromJson(data);
    });
  }

  Future<AppUser> me() {
    return guard(() async {
      final response = await _dio.get<Map<String, dynamic>>('/auth/me');
      final data = response.data;
      if (data == null) {
        throw const ServerException('Пустой ответ /auth/me');
      }
      final userJson = data['user'] is Map
          ? Map<String, dynamic>.from(data['user'] as Map)
          : data;
      return AppUser.fromJson(userJson);
    });
  }

  Future<List<AppUser>> listUsers() {
    return guard(() async {
      final response = await _dio.get<dynamic>('/users');
      final data = response.data;
      if (data is List) {
        return data
            .map((e) => AppUser.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(growable: false);
      }
      if (data is Map && data['items'] is List) {
        return (data['items'] as List)
            .map((e) => AppUser.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(growable: false);
      }
      return const [];
    });
  }

  Future<AppUser> updateUserRole({
    required int userId,
    required Role role,
  }) {
    return guard(() async {
      final response = await _dio.put<Map<String, dynamic>>(
        '/users/$userId/role',
        data: {'role': role.name},
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException('Пустой ответ смены роли');
      }
      final userJson = data['user'] is Map
          ? Map<String, dynamic>.from(data['user'] as Map)
          : data;
      return AppUser.fromJson(userJson);
    });
  }

  Future<AdminStats> fetchStats() {
    return guard(() async {
      final response = await _dio.get<Map<String, dynamic>>('/stats');
      final data = response.data;
      if (data == null) {
        throw const ServerException('Пустой ответ статистики');
      }
      return AdminStats.fromJson(data);
    });
  }

  Future<AuthSession> _authRequest(
    Future<Response<Map<String, dynamic>>> Function() call,
  ) {
    return guard(() async {
      final response = await call();
      final data = response.data;
      if (data == null) {
        throw const ServerException('Пустой ответ авторизации');
      }
      final tokens = _tokensFromJson(data);
      final userJson = data['user'] is Map
          ? Map<String, dynamic>.from(data['user'] as Map)
          : data;
      final user = AppUser.fromJson(userJson);
      return AuthSession(tokens: tokens, user: user);
    });
  }

  AuthTokens _tokensFromJson(Map<String, dynamic> json) {
    final access = json['accessToken'] as String? ??
        json['access_token'] as String? ??
        '';
    final refresh = json['refreshToken'] as String? ??
        json['refresh_token'] as String? ??
        '';
    if (access.isEmpty || refresh.isEmpty) {
      throw const ServerException('Токены не получены');
    }
    return AuthTokens(accessToken: access, refreshToken: refresh);
  }
}