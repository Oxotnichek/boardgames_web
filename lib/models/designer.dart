import 'json_helpers.dart';

class Designer {
  final int id;
  final String firstName;
  final String lastName;
  final String country;
  final String email;
  final String bio;
  final DateTime? deletedAt;

  const Designer({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.country,
    required this.email,
    this.bio = '',
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;

  String get fullName => '$firstName $lastName'.trim();

  Designer copyWith({
    String? firstName,
    String? lastName,
    String? country,
    String? email,
    String? bio,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return Designer(
      id: id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      country: country ?? this.country,
      email: email ?? this.email,
      bio: bio ?? this.bio,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'firstName': firstName,
        'lastName': lastName,
        'country': country,
        'email': email,
        'bio': bio,
        if (deletedAt != null) 'deletedAt': deletedAt!.toIso8601String(),
      };

  factory Designer.fromJson(Map<String, dynamic> json) {
    return Designer(
      id: jsonInt(json['id']),
      firstName: jsonString(json['firstName']),
      lastName: jsonString(json['lastName']),
      country: jsonString(json['country']),
      email: jsonString(json['email']),
      bio: jsonString(json['bio']),
      deletedAt: jsonDateTime(json['deletedAt']),
    );
  }
}