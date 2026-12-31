/// Validateurs de formulaires. Les messages sont passés par l'appelant (l10n).
abstract final class Validators {
  static final RegExp _email = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  static String? Function(String?) required(String message) =>
      (value) => (value == null || value.trim().isEmpty) ? message : null;

  static String? Function(String?) email(String message, {bool optional = false}) => (value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return optional ? null : message;
    return _email.hasMatch(v) ? null : message;
  };

  static String? Function(String?) integer(String message, {bool optional = true, int? min, int? max}) => (value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return optional ? null : message;
    final n = int.tryParse(v);
    if (n == null) return message;
    if (min != null && n < min) return message;
    if (max != null && n > max) return message;
    return null;
  };

  /// URL absolue, facultative.
  static String? Function(String?) url(String message) => (value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    final uri = Uri.tryParse(v);
    return uri != null && uri.hasScheme && uri.host.isNotEmpty ? null : message;
  };

  /// Combine plusieurs validateurs : renvoie la première erreur.
  static String? Function(String?) all(List<String? Function(String?)> validators) => (value) {
    for (final validator in validators) {
      final error = validator(value);
      if (error != null) return error;
    }
    return null;
  };
}
