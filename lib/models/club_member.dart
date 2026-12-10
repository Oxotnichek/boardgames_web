import 'json_helpers.dart';
import 'membership_card.dart';

class ClubMember {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final MembershipCard card;
  final DateTime? deletedAt;

  const ClubMember({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone = '',
    required this.card,
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;

  String get fullName => '$firstName $lastName'.trim();

  ClubMember copyWith({
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    MembershipCard? card,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return ClubMember(
      id: id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      card: card ?? this.card,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'phone': phone,
        'card': card.toJson(),
        if (deletedAt != null) 'deletedAt': deletedAt!.toIso8601String(),
      };

  factory ClubMember.fromJson(Map<String, dynamic> json) {
    return ClubMember(
      id: jsonInt(json['id']),
      firstName: jsonString(json['firstName']),
      lastName: jsonString(json['lastName']),
      email: jsonString(json['email']),
      phone: jsonString(json['phone']),
      card: MembershipCard.fromJson(jsonMap(json['card'])),
      deletedAt: jsonDateTime(json['deletedAt']),
    );
  }
}