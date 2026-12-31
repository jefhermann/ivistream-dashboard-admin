/// Pagination renvoyée par l'API dans l'enveloppe `DataResponse`.
///
/// Vit dans `core` (et non `shared/models`) car `DataResponse` en dépend et
/// `core` n'importe jamais `shared`.
class Pagination {
  const Pagination({this.page = 1, this.limit = 20, this.total = 0, this.totalPages = 0, this.nextCursor});

  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
    page: (json['page'] as num?)?.toInt() ?? 1,
    limit: (json['limit'] as num?)?.toInt() ?? 20,
    total: (json['total'] as num?)?.toInt() ?? 0,
    totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
    nextCursor: json['nextCursor']?.toString(),
  );

  final int page;
  final int limit;
  final int total;
  final int totalPages;

  /// Pagination par curseur (assets Mux) ; `null` = dernière page.
  final String? nextCursor;

  bool get hasNext => page < totalPages;
  bool get hasPrevious => page > 1;

  Map<String, dynamic> toJson() => {
    'page': page,
    'limit': limit,
    'total': total,
    'totalPages': totalPages,
    if (nextCursor != null) 'nextCursor': nextCursor,
  };
}

/// Une page d'éléments + sa pagination.
class Paginated<T> {
  const Paginated({this.items = const [], this.pagination = const Pagination()});

  final List<T> items;
  final Pagination pagination;
}
