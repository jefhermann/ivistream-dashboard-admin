import 'package:auto_route/auto_route.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/auth/auth.dart';
import 'package:ivistream_dashboard_admin/src/features/content_gender/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/content_gender/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/content_gender/presentation/widgets/widgets.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

@RoutePage()
class ContentGenderScreen extends ConsumerWidget {
  const ContentGenderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final query = ref.watch(genreQueryProvider);
    final genres = ref.watch(genresProvider);

    ref.listen(contentGenderControllerProvider, (_, next) {
      if (next.hasError && !next.isLoading) context.showError(next.error!.toLocalizedMessage(context));
    });

    Future<void> openForm([GenreModel? genre]) async {
      final saved = await GenreFormDialog.show(context, genre: genre);
      if (saved && context.mounted) context.showSuccess(genre == null ? l10n.genresCreated : l10n.genresUpdated);
    }

    Future<void> toggleActive(GenreModel genre, bool value) async {
      await ref
          .read(contentGenderControllerProvider.notifier)
          .updateGenre(genre.id ?? '', name: genre.name, isActive: value);
      if (context.mounted && !ref.read(contentGenderControllerProvider).hasError) {
        context.showSuccess(l10n.genresUpdated);
      }
    }

    // Suppression réservée au super admin (règle de l'API).
    final canDelete = ref.watch(currentAdminProvider.select((a) => a?.isSuperAdmin ?? false));

    Future<void> confirmDelete(GenreModel item) async {
      final confirmed = await showConfirmDialog(
        context,
        title: l10n.catalogDeleteTitle(item.name ?? ''),
        message: l10n.genresDeleteMessage,
        confirmLabel: l10n.commonDelete,
        icon: LucideIcons.trash2,
        destructive: true,
      );
      if (!confirmed) return;
      await ref.read(contentGenderControllerProvider.notifier).delete(item.id ?? '');
      if (context.mounted && !ref.read(contentGenderControllerProvider).hasError) {
        context.showSuccess(l10n.commonDeleted);
      }
    }

    return PageBody(
      onRefresh: () async {
        ref.invalidate(genresProvider);
        await ref.read(genresProvider.future);
      },
      children: [
        PageHeader(
          title: l10n.genresTitle,
          subtitle: genres.hasValue ? l10n.genresSubtitle(genres.requireValue.pagination.total) : l10n.commonLoading,
          actions: [AppButton(label: l10n.genresNew, icon: LucideIcons.plus, onPressed: openForm)],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: SearchField(
            width: 380,
            initialValue: query.search,
            hint: l10n.genresSearch,
            onChanged: ref.read(genreQueryProvider.notifier).search,
          ),
        ),
        switch (genres) {
          AsyncValue(:final value?) => AppTable<GenreModel>(
            items: value.items,
            pagination: value.pagination,
            onPageChanged: ref.read(genreQueryProvider.notifier).goToPage,
            isRefreshing: genres.isLoading,
            emptyMessage: query.search == null ? l10n.genresEmpty : l10n.commonNoResults,
            minWidth: 640,
            onRowTap: openForm,
            columns: [
              TableColumnDef(
                label: l10n.commonName,
                flex: 2,
                cell: (g) => Row(
                  children: [
                    AppAvatar(name: g.name ?? '?', size: 32, square: true),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        g.name ?? '—',
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              TableColumnDef(
                label: l10n.genresSlug,
                flex: 2,
                cell: (g) => Text(g.slug ?? '—', style: context.textTheme.bodySmall, overflow: TextOverflow.ellipsis),
              ),
              TableColumnDef(
                label: l10n.commonStatus,
                cell: (g) => StatusBadge(
                  g.isActive ?? false ? l10n.commonActive : l10n.commonInactive,
                  tone: g.isActive ?? false ? StatusTone.success : StatusTone.neutral,
                ),
              ),
            ],
            actionWidth: 160,
            actionBuilder: (g) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Tooltip(
                  message: g.isActive ?? false ? l10n.genresDeactivate : l10n.genresActivate,
                  child: Switch(value: g.isActive ?? false, onChanged: (v) => toggleActive(g, v)),
                ),
                IconButton(
                  tooltip: l10n.commonEdit,
                  icon: const Icon(LucideIcons.pencil, size: 18),
                  onPressed: () => openForm(g),
                ),
                if (canDelete)
                  IconButton(
                    tooltip: l10n.commonDelete,
                    icon: Icon(LucideIcons.trash2, size: 18, color: context.colors.error),
                    onPressed: () => confirmDelete(g),
                  ),
              ],
            ),
          ),
          AsyncValue(:final error?) => ErrorView(error: error, onRetry: () => ref.invalidate(genresProvider)),
          _ => const LoadingView(),
        },
      ],
    );
  }
}
