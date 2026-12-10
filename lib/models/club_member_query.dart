class ClubMemberQuery {
  final String search;
  final String? cardStatus;
  final String sortField;
  final bool sortAscending;
  final int page;
  final int size;
  final bool includeDeleted;

  const ClubMemberQuery({
    this.search = '',
    this.cardStatus,
    this.sortField = 'lastName',
    this.sortAscending = true,
    this.page = 1,
    this.size = 10,
    this.includeDeleted = false,
  });

  ClubMemberQuery copyWith({
    String? search,
    Object? cardStatus = _unset,
    String? sortField,
    bool? sortAscending,
    int? page,
    int? size,
    bool? includeDeleted,
  }) {
    return ClubMemberQuery(
      search: search ?? this.search,
      cardStatus: cardStatus == _unset
          ? this.cardStatus
          : cardStatus as String?,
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
    if (cardStatus != null && cardStatus!.isNotEmpty) {
      params['cardStatus'] = cardStatus!;
    }
    if (sortField != 'lastName' || !sortAscending) {
      params['sort'] = sortAscending ? sortField : '$sortField,desc';
    }
    if (page != 1) params['page'] = '$page';
    if (size != 10) params['size'] = '$size';
    if (includeDeleted) params['includeDeleted'] = '1';
    return params;
  }

  factory ClubMemberQuery.fromQueryParameters(Map<String, String> params) {
    final sortRaw = params['sort'] ?? 'lastName';
    final sortParts = sortRaw.split(',');
    final sortField = sortParts.first.isEmpty ? 'lastName' : sortParts.first;
    final sortAscending =
        sortParts.length < 2 || sortParts[1].toLowerCase() != 'desc';

    return ClubMemberQuery(
      search: params['search'] ?? '',
      cardStatus: params['cardStatus'],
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
