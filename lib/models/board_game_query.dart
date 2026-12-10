class BoardGameQuery {
  final String search;
  final int? genreId;
  final int? publisherId;
  final int? designerId;
  final int? yearFrom;
  final int? yearTo;
  final String sortField;
  final bool sortAscending;
  final int page;
  final int size;
  final bool includeDeleted;

  const BoardGameQuery({
    this.search = '',
    this.genreId,
    this.publisherId,
    this.designerId,
    this.yearFrom,
    this.yearTo,
    this.sortField = 'title',
    this.sortAscending = true,
    this.page = 1,
    this.size = 10,
    this.includeDeleted = false,
  });

  BoardGameQuery copyWith({
    String? search,
    Object? genreId = _unset,
    Object? publisherId = _unset,
    Object? designerId = _unset,
    Object? yearFrom = _unset,
    Object? yearTo = _unset,
    String? sortField,
    bool? sortAscending,
    int? page,
    int? size,
    bool? includeDeleted,
  }) {
    return BoardGameQuery(
      search: search ?? this.search,
      genreId: genreId == _unset ? this.genreId : genreId as int?,
      publisherId: publisherId == _unset
          ? this.publisherId
          : publisherId as int?,
      designerId: designerId == _unset ? this.designerId : designerId as int?,
      yearFrom: yearFrom == _unset ? this.yearFrom : yearFrom as int?,
      yearTo: yearTo == _unset ? this.yearTo : yearTo as int?,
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
    if (genreId != null) params['genreId'] = '$genreId';
    if (publisherId != null) params['publisherId'] = '$publisherId';
    if (designerId != null) params['designerId'] = '$designerId';
    if (yearFrom != null) params['yearFrom'] = '$yearFrom';
    if (yearTo != null) params['yearTo'] = '$yearTo';
    if (sortField != 'title' || !sortAscending) {
      params['sort'] = sortAscending ? sortField : '$sortField,desc';
    }
    if (page != 1) params['page'] = '$page';
    if (size != 10) params['size'] = '$size';
    if (includeDeleted) params['includeDeleted'] = '1';
    return params;
  }

  factory BoardGameQuery.fromQueryParameters(Map<String, String> params) {
    final sortRaw = params['sort'] ?? 'title';
    final sortParts = sortRaw.split(',');
    final sortField = sortParts.first.isEmpty ? 'title' : sortParts.first;
    final sortAscending =
        sortParts.length < 2 || sortParts[1].toLowerCase() != 'desc';

    return BoardGameQuery(
      search: params['search'] ?? '',
      genreId: int.tryParse(params['genreId'] ?? ''),
      publisherId: int.tryParse(params['publisherId'] ?? ''),
      designerId: int.tryParse(params['designerId'] ?? ''),
      yearFrom: int.tryParse(params['yearFrom'] ?? ''),
      yearTo: int.tryParse(params['yearTo'] ?? ''),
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
