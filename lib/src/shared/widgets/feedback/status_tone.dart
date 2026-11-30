import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Tonalité sémantique d'un badge, d'une alerte ou d'un snackbar.
enum StatusTone {
  success(Color(0xFF10B981), LucideIcons.circleCheck),
  warning(Color(0xFFF59E0B), LucideIcons.triangleAlert),
  danger(Color(0xFFEF4444), LucideIcons.circleAlert),
  info(Color(0xFF3B82F6), LucideIcons.info),
  primary(Color(0xFF0099D1), LucideIcons.sparkles),
  violet(Color(0xFF8B5CF6), LucideIcons.star),
  neutral(Color(0xFF64748B), LucideIcons.circle);

  const StatusTone(this.color, this.icon);

  final Color color;
  final IconData icon;
}
