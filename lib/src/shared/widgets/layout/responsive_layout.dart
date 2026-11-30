import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/shared/extensions/build_context_extension.dart';

/// Choisit un widget selon la largeur disponible.
class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({super.key, required this.mobile, this.tablet, required this.desktop});

  final Widget mobile;
  final Widget? tablet;
  final Widget desktop;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth >= Breakpoints.desktop) return desktop;
      if (constraints.maxWidth >= Breakpoints.tablet) return tablet ?? desktop;
      return mobile;
    },
  );
}

/// Grille responsive : nombre de colonnes déduit de [minItemWidth].
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.children,
    this.minItemWidth = 260,
    this.spacing = 16,
    this.maxColumns = 4,
  });

  final List<Widget> children;
  final double minItemWidth;
  final double spacing;
  final int maxColumns;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = (constraints.maxWidth / (minItemWidth + spacing)).floor().clamp(1, maxColumns);
      final itemWidth = (constraints.maxWidth - spacing * (columns - 1)) / columns;
      return Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: [for (final child in children) SizedBox(width: itemWidth, child: child)],
      );
    },
  );
}
