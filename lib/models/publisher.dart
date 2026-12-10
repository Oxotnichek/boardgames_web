import 'json_helpers.dart';

class Publisher {
  final int id;
  final String name;
  final String country;
  final int foundedYear;
  final String city;
  final String website;
  final DateTime? deletedAt;

  const Publisher({
    required this.id,
    required this.name,
    required this.country,
    required this.foundedYear,
    required this.city,
    required this.website,
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;

  Publisher copyWith({
    String? name,
    String? country,
    int? foundedYear,
    String? city,
    String? website,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return Publisher(
      id: id,
      name: name ?? this.name,
      country: country ?? this.country,
      foundedYear: foundedYear ?? this.foundedYear,
      city: city ?? this.city,
      website: website ?? this.website,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'country': country,
        'foundedYear': foundedYear,
        'city': city,
        'website': website,
        if (deletedAt != null) 'deletedAt': deletedAt!.toIso8601String(),
      };

  factory Publisher.fromJson(Map<String, dynamic> json) {
    return Publisher(
      id: jsonInt(json['id']),
      name: jsonString(json['name']),
      country: jsonString(json['country']),
      foundedYear: jsonInt(json['foundedYear']),
      city: jsonString(json['city']),
      website: jsonString(json['website']),
      deletedAt: jsonDateTime(json['deletedAt']),
    );
  }
}