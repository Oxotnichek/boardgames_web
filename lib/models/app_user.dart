import 'role.dart';

class AppUser {
  final int id;
  final String username;
  final String displayName;
  final Role role;

  const AppUser({
    required this.id,
    required this.username,
    required this.displayName,
    required this.role,
  });

  bool has(Role required) => role.has(required);

  AppUser copyWith({
    int? id,
    String? username,
    String? displayName,
    Role? role,
  }) {
    return AppUser(
      id: id ?? this.id,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
    );
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final roleRaw = json['role'];
    final role = roleRaw is String
        ? Role.parse(roleRaw)
        : Role.member;
    return AppUser(
      id: (json['id'] as num).toInt(),
      username: json['username'] as String? ?? '',
      displayName: json['displayName'] as String? ??
          json['display_name'] as String? ??
          json['username'] as String? ??
          '',
      role: role,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'displayName': displayName,
        'role': role.name,
      };
}