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
}
