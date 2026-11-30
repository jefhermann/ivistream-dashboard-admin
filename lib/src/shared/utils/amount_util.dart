import 'package:intl/intl.dart';

/// Formatage des montants et nombres.
abstract final class AmountUtil {
  static final NumberFormat _integer = NumberFormat.decimalPattern('fr_FR');
  static final NumberFormat _compact = NumberFormat.compact(locale: 'fr_FR');

  /// 1 234 567
  static String format(num value) => _integer.format(value);

  /// 1,2 M
  static String compact(num value) => _compact.format(value);

  /// 1 234 567 XOF
  static String money(num value, [String currency = 'XOF']) => '${_integer.format(value.round())} $currency';

  /// 12,5 %
  static String percent(num value, {int decimals = 1}) =>
      '${NumberFormat.decimalPatternDigits(locale: 'fr_FR', decimalDigits: decimals).format(value)} %';

  /// Minutes → « 3 h 20 min ».
  static String duration(int minutes) {
    if (minutes < 60) return '$minutes min';
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    return rest == 0 ? '${format(hours)} h' : '${format(hours)} h $rest min';
  }
}
