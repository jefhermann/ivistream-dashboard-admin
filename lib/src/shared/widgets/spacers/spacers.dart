import 'package:gap/gap.dart';

/// Espacements standard (fonctionnent en ligne comme en colonne).
abstract final class Spacers {
  static const Gap xs = Gap(4);
  static const Gap sm = Gap(8);
  static const Gap md = Gap(16);
  static const Gap lg = Gap(24);
  static const Gap xl = Gap(32);
}
