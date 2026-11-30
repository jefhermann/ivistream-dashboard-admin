import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/app/locale_notifier.dart';
import 'package:ivistream_dashboard_admin/src/app/theme/theme.dart';
import 'package:ivistream_dashboard_admin/src/features/auth/auth.dart';
import 'package:ivistream_dashboard_admin/src/features/dashboard/presentation/widgets/role_label.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Barre supérieure : titre de la section, thème, langue, menu utilisateur.
class TopBar extends ConsumerWidget {
  const TopBar({super.key, required this.title, this.leading, required this.onSignOut});

  final String title;
  final Widget? leading;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final admin = ref.watch(currentAdminProvider);
    final themeMode = ref.watch(themeModeProvider);
    final language = ref.watch(localeProvider);
    final l10n = context.l10n;
    final isDark = themeMode == ThemeMode.dark;

    return Container(
      height: 68,
      padding: EdgeInsets.symmetric(horizontal: context.isMobile ? 8 : 24),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(bottom: BorderSide(color: palette.border)),
      ),
      child: Row(
        children: [
          ?leading,
          Expanded(
            child: Text(title, style: context.textTheme.titleMedium, overflow: TextOverflow.ellipsis),
          ),
          PopupMenuButton<AppLanguage>(
            tooltip: l10n.languageLabel,
            initialValue: language,
            onSelected: (value) => ref.read(localeProvider.notifier).set(value),
            itemBuilder: (_) => [
              for (final lang in AppLanguage.values)
                PopupMenuItem(value: lang, child: Text('${lang.flag}  ${lang.label}')),
            ],
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Text(language.flag, style: const TextStyle(fontSize: 18)),
            ),
          ),
          IconButton(
            tooltip: isDark ? l10n.themeLight : l10n.themeDark,
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
            icon: Icon(isDark ? LucideIcons.sun : LucideIcons.moon, size: 20),
          ),
          const SizedBox(width: 8),
          if (admin != null)
            PopupMenuButton<void>(
              tooltip: admin.displayName,
              offset: const Offset(0, 52),
              itemBuilder: (_) => [
                PopupMenuItem<void>(
                  enabled: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(admin.displayName, style: context.textTheme.titleSmall),
                      Text(admin.email, style: context.textTheme.bodySmall),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem<void>(
                  onTap: onSignOut,
                  child: Row(
                    children: [
                      Icon(LucideIcons.logOut, size: 18, color: context.colors.error),
                      const SizedBox(width: 12),
                      Text(l10n.authSignOut, style: TextStyle(color: context.colors.error)),
                    ],
                  ),
                ),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    if (!context.isMobile)
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(admin.displayName, style: context.textTheme.labelLarge),
                          Text(
                            admin.role.label(l10n),
                            style: context.textTheme.labelSmall?.copyWith(color: context.colors.primary),
                          ),
                        ],
                      ),
                    const SizedBox(width: 10),
                    AppAvatar(name: admin.displayName),
                    const SizedBox(width: 4),
                    Icon(LucideIcons.chevronDown, size: 16, color: palette.textMuted),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
