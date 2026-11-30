import 'package:material_ui/material_ui.dart';

/// Corps de page défilant, centré avec une largeur maximale (lisibilité sur
/// très grands écrans), padding adapté à la taille d'écran.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children, this.maxWidth = 1440, this.spacing = 24, this.onRefresh});

  final List<Widget> children;
  final double maxWidth;
  final double spacing;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final padding = width < 768 ? 16.0 : 28.0;
    final content = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(padding),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[if (i > 0) SizedBox(height: spacing), children[i]],
            ],
          ),
        ),
      ),
    );
    return onRefresh == null ? content : RefreshIndicator(onRefresh: onRefresh!, child: content);
  }
}
