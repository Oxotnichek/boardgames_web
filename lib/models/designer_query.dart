class DesignerQuery {
  final String search;
  final String? country;
  final String sortField;
  final bool sortAscending;
  final int page;
  final int size;
  final bool includeDeleted;

  const DesignerQuery({
    this.search = '',
    this.country,
    this.sortField = 'lastName',
    this.sortAscending = true,
    this.page = 1,
    this.size = 10,
    this.includeDeleted = false,
  });

  DesignerQuery copyWith({
    String? search,
    Object? country = _unset,
    String? sortField,
    bool? sortAscending,
    int? page,
    int? size,
    bool? includeDeleted,
  }) {
    return DesignerQuery(
      search: search ?? this.search,
      country: country == _unset ? this.country : country as String?,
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
    if (sortField != 'lastName' || !sortAscending) {
      params['sort'] = sortAscending ? sortField : '$sortField,desc';
    }
    if (page != 1) params['page'] = '$page';
    if (size != 10) params['size'] = '$size';
    if (includeDeleted) params['includeDeleted'] = '1';
    return params;
  }

  factory DesignerQuery.fromQueryParameters(Map<String, String> params) {
    final sortRaw = params['sort'] ?? 'lastName';
    final sortParts = sortRaw.split(',');
    final sortField = sortParts.first.isEmpty ? 'lastName' : sortParts.first;
    final sortAscending =
        sortParts.length < 2 || sortParts[1].toLowerCase() != 'desc';

    return DesignerQuery(
      search: params['search'] ?? '',
      country: params['country'],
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
