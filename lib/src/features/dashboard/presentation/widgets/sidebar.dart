import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/gen/assets.gen.dart';
import 'package:ivistream_dashboard_admin/src/app/theme/theme.dart';
import 'package:ivistream_dashboard_admin/src/features/dashboard/presentation/widgets/nav_destination.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Menu latéral : logo, sections, entrée active, bouton réduire.
class Sidebar extends StatelessWidget {
  const Sidebar({
    super.key,
    required this.sections,
    required this.activeIndex,
    required this.onSelect,
    this.collapsed = false,
    this.onToggleCollapsed,
    this.footer,
  });

  final List<NavSection> sections;
  final int activeIndex;
  final ValueChanged<int> onSelect;
  final bool collapsed;
  final VoidCallback? onToggleCollapsed;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      width: collapsed ? 76 : 260,
      decoration: BoxDecoration(
        color: palette.sidebar,
        border: Border(right: BorderSide(color: palette.border)),
      ),
      // Pendant l'animation d'ouverture, la largeur passe par des valeurs
      // trop étroites pour les libellés : on reste en mode compact tant que
      // la largeur réelle ne suffit pas.
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = collapsed || constraints.maxWidth < _expandedMinWidth;
          return _buildContent(context, compact);
        },
      ),
    );
  }

  static const double _expandedMinWidth = 200;

  Widget _buildContent(BuildContext context, bool collapsed) {
    final palette = context.palette;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 72,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: collapsed ? 16 : 20),
            child: Row(
              mainAxisAlignment: collapsed
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Assets.images.logo.image(
                    width: 36,
                    height: 36,
                    cacheWidth: 72,
                  ),
                ),
                if (!collapsed) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('IviStream', style: context.textTheme.titleMedium),
                        Text(
                          'ADMIN',
                          style: context.textTheme.labelSmall?.copyWith(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              for (final section in sections) ...[
                if (section.title != null && !collapsed)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 18, 12, 6),
                    child: Text(
                      section.title!(l10n).toUpperCase(),
                      style: context.textTheme.labelSmall?.copyWith(
                        color: palette.textMuted,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                      ),
                    ),
                  )
                else if (section.title != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Divider(color: palette.border),
                  ),
                for (final item in section.items)
                  _SidebarTile(
                    icon: item.icon,
                    label: item.label(l10n),
                    active: item.index == activeIndex,
                    collapsed: collapsed,
                    onTap: () => onSelect(item.index),
                  ),
              ],
            ],
          ),
        ),
        ?footer,
        if (onToggleCollapsed != null)
          Padding(
            padding: const EdgeInsets.all(12),
            child: _SidebarTile(
              icon: collapsed
                  ? LucideIcons.panelLeftOpen
                  : LucideIcons.panelLeftClose,
              label: collapsed ? l10n.navExpand : l10n.navCollapse,
              active: false,
              collapsed: collapsed,
              onTap: onToggleCollapsed!,
            ),
          ),
      ],
    );
  }
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    required this.icon,
    required this.label,
    required this.active,
    required this.collapsed,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final bool collapsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final primary = context.colors.primary;
    final color = active ? primary : palette.textSecondary;
    final tile = Material(
      color: active ? palette.sidebarActive : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 42,
          padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 12),
          child: Row(
            mainAxisAlignment: collapsed
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: [
              Icon(icon, size: 19, color: color),
              if (!collapsed) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: active ? primary : palette.textPrimary,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
                if (active)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: primary,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: collapsed
          ? Tooltip(message: label, preferBelow: false, child: tile)
          : tile,
    );
  }
}
