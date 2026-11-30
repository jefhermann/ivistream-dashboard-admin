import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/app/theme/theme.dart';

/// Affiche d'un contenu (ratio 2:3) avec repli sur une icône.
class ContentPoster extends StatelessWidget {
  const ContentPoster({super.key, this.url, this.width = 40, this.radius = 8});

  final String? url;
  final double width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final height = width * 1.5;
    final placeholder = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(LucideIcons.clapperboard, color: AppColors.warning, size: width * .4),
    );
    if (url == null || url!.isEmpty) return placeholder;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.network(
        url!,
        width: width,
        height: height,
        fit: BoxFit.cover,
        cacheWidth: (width * 2).round(),
        errorBuilder: (_, _, _) => placeholder,
      ),
    );
  }
}

/// Vignette vidéo 16:9 avec repli.
class VideoThumbnail extends StatelessWidget {
  const VideoThumbnail({super.key, this.url, this.width = 96, this.icon = LucideIcons.film});

  final String? url;
  final double width;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final height = width * 9 / 16;
    final placeholder = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: context.palette.surfaceMuted, borderRadius: BorderRadius.circular(6)),
      child: Icon(icon, size: 18, color: context.palette.textMuted),
    );
    if (url == null || url!.isEmpty) return placeholder;
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Image.network(
        url!,
        width: width,
        height: height,
        fit: BoxFit.cover,
        cacheWidth: (width * 2).round(),
        errorBuilder: (_, _, _) => placeholder,
      ),
    );
  }
}
