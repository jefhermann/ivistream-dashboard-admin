import 'package:ivistream_dashboard_admin/src/core/network/pagination.dart';

/// Enveloppe standard des réponses du backend :
/// `{ hasError, code, message, item | items, pagination }`.
class DataResponse<T> {
  const DataResponse({this.item, this.items, this.message, this.statusCode, this.hasError = false, this.pagination});

  /// Signature reconnue par Retrofit (`genericArgumentFactories`).
  factory DataResponse.fromJson(Map<String, dynamic> json, T Function(Object? json) fromJsonT) {
    final hasError = json['hasError'] as bool? ?? json['error'] as bool? ?? false;
    final rawPagination = json['pagination'];

    T? item;
    List<T>? items;
    if (!hasError) {
      final rawItem = json['item'];
      final rawItems = json['items'];
      if (rawItems is List) {
        items = rawItems.map(fromJsonT).toList();
      } else if (rawItem is List) {
        items = rawItem.map(fromJsonT).toList();
      }
      if (rawItem is Map) {
        item = fromJsonT(Map<String, dynamic>.from(rawItem));
      } else if (rawItems is Map) {
        item = fromJsonT(Map<String, dynamic>.from(rawItems));
      }
    }

    final rawMessage = json['message'];
    return DataResponse(
      item: item,
      items: items,
      hasError: hasError,
      statusCode: (json['code'] as num?)?.toInt(),
      message: rawMessage is String ? rawMessage : (rawMessage is List ? rawMessage.join('\n') : null),
      pagination: rawPagination is Map ? Pagination.fromJson(Map<String, dynamic>.from(rawPagination)) : null,
    );
  }

  final T? item;
  final List<T>? items;
  final String? message;
  final int? statusCode;
  final bool hasError;
  final Pagination? pagination;

  /// Liste paginée prête à l'emploi.
  Paginated<T> get paginated => Paginated(items: items ?? const [], pagination: pagination ?? const Pagination());

  Map<String, dynamic> toJson(Object? Function(T value) toJsonT) => {
    'hasError': hasError,
    'code': statusCode,
    'message': message,
    if (item != null) 'item': toJsonT(item as T),
    if (items != null) 'items': items!.map(toJsonT).toList(),
    if (pagination != null) 'pagination': pagination!.toJson(),
  };
}

/// Réponse sans contenu exploitable (`void` côté métier).
typedef EmptyResponse = DataResponse<Object?>;
