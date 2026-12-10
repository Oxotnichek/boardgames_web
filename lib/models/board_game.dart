class BoardGame {
  final int id;
  final String title;
  final String sku;
  final int year;
  final int minPlayers;
  final int maxPlayers;
  final int playTimeMinutes;
  final int ageFrom;
  final double complexity;
  final int publisherId;
  final List<int> genreIds;
  final int stockTotal;
  final int stockAvailable;
  final DateTime? deletedAt;

  const BoardGame({
    required this.id,
    required this.title,
    required this.sku,
    required this.year,
    required this.minPlayers,
    required this.maxPlayers,
    required this.playTimeMinutes,
    required this.ageFrom,
    required this.complexity,
    required this.publisherId,
    required this.genreIds,
    required this.stockTotal,
    required this.stockAvailable,
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;

  String get playersLabel =>
      minPlayers == maxPlayers ? '$minPlayers' : '$minPlayers–$maxPlayers';

  BoardGame copyWith({
    String? title,
    String? sku,
    int? year,
    int? minPlayers,
    int? maxPlayers,
    int? playTimeMinutes,
    int? ageFrom,
    double? complexity,
    int? publisherId,
    List<int>? genreIds,
    int? stockTotal,
    int? stockAvailable,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return BoardGame(
      id: id,
      title: title ?? this.title,
      sku: sku ?? this.sku,
      year: year ?? this.year,
      minPlayers: minPlayers ?? this.minPlayers,
      maxPlayers: maxPlayers ?? this.maxPlayers,
      playTimeMinutes: playTimeMinutes ?? this.playTimeMinutes,
      ageFrom: ageFrom ?? this.ageFrom,
      complexity: complexity ?? this.complexity,
      publisherId: publisherId ?? this.publisherId,
      genreIds: genreIds ?? this.genreIds,
      stockTotal: stockTotal ?? this.stockTotal,
      stockAvailable: stockAvailable ?? this.stockAvailable,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }
}
