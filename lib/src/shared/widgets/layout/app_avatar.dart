import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/shared/extensions/string_extension.dart';

/// Avatar : image distante si disponible, sinon initiales.
class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, required this.name, this.imageUrl, this.size = 36, this.color, this.square = false});

  final String name;
  final String? imageUrl;
  final double size;
  final Color? color;
  final bool square;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    final radius = BorderRadius.circular(square ? size * .25 : size);
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c.withValues(alpha: .12), borderRadius: radius),
      child: Text(
        name.initials,
        style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: size * .38),
      ),
    );
    if (imageUrl == null || imageUrl!.isEmpty) return fallback;
    return ClipRRect(
      borderRadius: radius,
      child: Image.network(
        imageUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: (size * 2).round(),
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}
