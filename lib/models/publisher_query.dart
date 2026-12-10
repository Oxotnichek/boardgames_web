class PublisherQuery {
  final String search;
  final String? country;
  final int? foundedFrom;
  final int? foundedTo;
  final String sortField;
  final bool sortAscending;
  final int page;
  final int size;
  final bool includeDeleted;

  const PublisherQuery({
    this.search = '',
    this.country,
    this.foundedFrom,
    this.foundedTo,
    this.sortField = 'name',
    this.sortAscending = true,
    this.page = 1,
    this.size = 10,
    this.includeDeleted = false,
  });

  PublisherQuery copyWith({
    String? search,
    Object? country = _unset,
    Object? foundedFrom = _unset,
    Object? foundedTo = _unset,
    String? sortField,
    bool? sortAscending,
    int? page,
    int? size,
    bool? includeDeleted,
  }) {
    return PublisherQuery(
      search: search ?? this.search,
      country: country == _unset ? this.country : country as String?,
      foundedFrom: foundedFrom == _unset
          ? this.foundedFrom
          : foundedFrom as int?,
      foundedTo: foundedTo == _unset ? this.foundedTo : foundedTo as int?,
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
    if (country != null && country!.isNotEmpty) params['country'] = country!;
    if (foundedFrom != null) params['foundedFrom'] = '$foundedFrom';
    if (foundedTo != null) params['foundedTo'] = '$foundedTo';
    if (sortField != 'name' || !sortAscending) {
      params['sort'] = sortAscending ? sortField : '$sortField,desc';
    }
    if (page != 1) params['page'] = '$page';
    if (size != 10) params['size'] = '$size';
    if (includeDeleted) params['includeDeleted'] = '1';
    return params;
  }

  factory PublisherQuery.fromQueryParameters(Map<String, String> params) {
    final sortRaw = params['sort'] ?? 'name';
    final sortParts = sortRaw.split(',');
    final sortField = sortParts.first.isEmpty ? 'name' : sortParts.first;
    final sortAscending =
        sortParts.length < 2 || sortParts[1].toLowerCase() != 'desc';

    return PublisherQuery(
      search: params['search'] ?? '',
      country: params['country'],
      foundedFrom: int.tryParse(params['foundedFrom'] ?? ''),
      foundedTo: int.tryParse(params['foundedTo'] ?? ''),
      sortField: sortField,
      sortAscending: sortAscending,
      page: int.tryParse(params['page'] ?? '') ?? 1,
      size: int.tryParse(params['size'] ?? '') ?? 10,
      includeDeleted:
          params['includeDeleted'] == '1' || params['includeDeleted'] == 'true',
    );
  }

  static const _unset = Object();
}
