import 'package:intl/intl.dart';

extension DateTimeX on DateTime {
  /// 12/03/2025
  String get shortDate => DateFormat('dd/MM/yyyy').format(toLocal());

  /// 12 mars 2025
  String longDate([String? locale]) => DateFormat.yMMMMd(locale).format(toLocal());

  /// 12/03/2025 14:05
  String get dateTime => DateFormat('dd/MM/yyyy HH:mm').format(toLocal());
}

extension DateStringX on String? {
  /// Parse une date ISO (API) ; `null` si vide ou invalide.
  DateTime? get toDateOrNull => this == null || this!.isEmpty ? null : DateTime.tryParse(this!);

  /// Date courte formatée, ou [fallback].
  String toShortDate([String fallback = '—']) => toDateOrNull?.shortDate ?? fallback;

  /// Date + heure formatées, ou [fallback].
  String toDateTime([String fallback = '—']) => toDateOrNull?.dateTime ?? fallback;
}
