import 'json_helpers.dart';

class MembershipCard {
  final String number;
  final DateTime issuedAt;
  final DateTime expiresAt;
  final String status;

  const MembershipCard({
    required this.number,
    required this.issuedAt,
    required this.expiresAt,
    required this.status,
  });

  bool get isActive => status == 'active';

  MembershipCard copyWith({
    String? number,
    DateTime? issuedAt,
    DateTime? expiresAt,
    String? status,
  }) {
    return MembershipCard(
      number: number ?? this.number,
      issuedAt: issuedAt ?? this.issuedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() => {
        'number': number,
        'issuedAt': issuedAt.toIso8601String(),
        'expiresAt': expiresAt.toIso8601String(),
        'status': status,
      };

  factory MembershipCard.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    return MembershipCard(
      number: jsonString(json['number']),
      issuedAt: jsonDateTime(json['issuedAt']) ?? now,
      expiresAt: jsonDateTime(json['expiresAt']) ??
          now.add(const Duration(days: 365)),
      status: _normalizeStatus(jsonString(json['status'], fallback: 'active')),
    );
  }

  static String _normalizeStatus(String raw) {
    const allowed = {'active', 'expired', 'blocked'};
    final lower = raw.toLowerCase();
    return allowed.contains(lower) ? lower : 'active';
  }
}