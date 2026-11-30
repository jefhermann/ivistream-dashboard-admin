import 'package:material_ui/material_ui.dart';

/// Indicateur de chargement centré.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.padding = const EdgeInsets.all(32), this.size = 28});

  final EdgeInsets padding;
  final double size;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Center(
      child: SizedBox.square(dimension: size, child: const CircularProgressIndicator(strokeWidth: 2.6)),
    ),
  );
}
