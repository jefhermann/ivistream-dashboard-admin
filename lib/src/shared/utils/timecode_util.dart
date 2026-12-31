/// Conversion secondes ↔ « h:mm:ss » / « m:ss » (marqueurs vidéo).
abstract final class TimecodeUtil {
  /// 95 → « 1:35 », 3725 → « 1:02:05 ».
  static String format(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = (seconds % 60).toString().padLeft(2, '0');
    return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
  }

  /// Accepte « 95 », « 1:35 » ou « 1:02:05 ». `null` si le format est invalide.
  static int? parse(String value) {
    final parts = value.trim().split(':');
    if (parts.length > 3 || parts.any((p) => !RegExp(r'^\d+$').hasMatch(p))) return null;
    final numbers = parts.map(int.parse).toList();
    // Après le premier segment, minutes et secondes restent < 60.
    if (numbers.skip(1).any((n) => n >= 60)) return null;
    return numbers.fold<int>(0, (total, n) => total * 60 + n);
  }
}
