extension StringX on String {
  /// Initiales (2 max) : « Jean Dupont » → « JD ».
  String get initials {
    final parts = trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    String first(String s) => String.fromCharCode(s.runes.first).toUpperCase();
    if (parts.length == 1) return first(parts.first);
    return first(parts.first) + first(parts.last);
  }

  String get capitalized => isEmpty ? this : this[0].toUpperCase() + substring(1);
}

extension NullableStringX on String? {
  bool get isNullOrBlank => this == null || this!.trim().isEmpty;

  /// `null` si vide, sinon la chaîne trimée.
  String? get trimmedOrNull => isNullOrBlank ? null : this!.trim();

  /// Valeur ou repli si vide.
  String or(String fallback) => isNullOrBlank ? fallback : this!;
}
