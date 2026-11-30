import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';

/// Pile de navigation propre à l'onglet « Contenus » (liste → détail → édition).
@RoutePage()
class ContentsShellScreen extends StatelessWidget {
  const ContentsShellScreen({super.key});

  @override
  Widget build(BuildContext context) => const AutoRouter();
}
