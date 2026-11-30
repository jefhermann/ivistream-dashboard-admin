import 'package:flutter/foundation.dart' show immutable;

/// Paramètres d'une liste paginée avec recherche (filtres simples).
@immutable
class PageQuery {
  const PageQuery({this.page = 1, this.search, this.limit = 20});

  final int page;
  final String? search;
  final int limit;

  /// Nouvelle recherche → retour en page 1.
  PageQuery withSearch(String? value) =>
      PageQuery(search: (value?.trim().isEmpty ?? true) ? null : value!.trim(), limit: limit);

  PageQuery withPage(int value) => PageQuery(page: value, search: search, limit: limit);

  @override
  bool operator ==(Object other) =>
      other is PageQuery && other.page == page && other.search == search && other.limit == limit;

  @override
  int get hashCode => Object.hash(page, search, limit);
}
