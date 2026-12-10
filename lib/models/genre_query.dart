class GenreQuery {
  final String search;
  final String sortField;
  final bool sortAscending;
  final int page;
  final int size;
  final bool includeDeleted;

  const GenreQuery({
    this.search = '',
    this.sortField = 'name',
    this.sortAscending = true,
    this.page = 1,
    this.size = 10,
    this.includeDeleted = false,
  });

  GenreQuery copyWith({
    String? search,
    String? sortField,
    bool? sortAscending,
    int? page,
    int? size,
    bool? includeDeleted,
  }) {
    return GenreQuery(
      search: search ?? this.search,
      sortField: sortField ?? this.sortField,
      sortAscending: sortAscending ?? this.sortAscending,
      page: page ?? 1,
      size: size ?? this.size,
      includeDeleted: includeDeleted ?? this.includeDeleted,
    );
  }

  Map<String, String> toQueryParameters() {
    final params = <String, String>{};
    if (search.trim().isNotEmpty) params['search'] = search.trim();
    if (sortField != 'name' || !sortAscending) {
      params['sort'] = sortAscending ? sortField : '$sortField,desc';
    }
    if (page != 1) params['page'] = '$page';
    if (size != 10) params['size'] = '$size';
    if (includeDeleted) params['includeDeleted'] = '1';
    return params;
  }

  factory GenreQuery.fromQueryParameters(Map<String, String> params) {
    final sortRaw = params['sort'] ?? 'name';
    final sortParts = sortRaw.split(',');
    final sortField = sortParts.first.isEmpty ? 'name' : sortParts.first;
    final sortAscending =
        sortParts.length < 2 || sortParts[1].toLowerCase() != 'desc';

    return GenreQuery(
      search: params['search'] ?? '',
      sortField: sortField,
      sortAscending: sortAscending,
      page: int.tryParse(params['page'] ?? '') ?? 1,
      size: int.tryParse(params['size'] ?? '') ?? 10,
      includeDeleted:
          params['includeDeleted'] == '1' || params['includeDeleted'] == 'true',
    );
  }
}
