import 'package:auto_route/auto_route.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/featured/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/featured/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/featured/presentation/widgets/widgets.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Contenus mis à la une sur l'accueil de l'application.
@RoutePage()
class FeaturedScreen extends ConsumerWidget {
  const FeaturedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(featuredStateProvider);
    final featured = ref.watch(featuredProvider);

    ref.listen(featuredControllerProvider, (_, next) {
      if (next.hasError && !next.isLoading) context.showError(next.error!.toLocalizedMessage(context));
    });

    Future<void> openForm([FeaturedModel? item]) async {
      final saved = await FeaturedFormDialog.show(context, featured: item);
      if (saved && context.mounted) context.showSuccess(item == null ? l10n.featuredCreated : l10n.commonSaved);
    }

    Future<void> remove(FeaturedModel item) async {
      final confirmed = await showConfirmDialog(
        context,
        title: l10n.featuredRemoveTitle(item.content?.title ?? ''),
        message: l10n.featuredRemoveMessage,
        confirmLabel: l10n.commonRemove,
        icon: LucideIcons.trash2,
        destructive: true,
      );
      if (!confirmed) return;
      final ok = await ref.read(featuredControllerProvider.notifier).delete(item.id);
      if (ok && context.mounted) context.showSuccess(l10n.featuredRemoved);
    }

    return PageBody(
      onRefresh: () async {
        ref.invalidate(featuredProvider);
        await ref.read(featuredProvider.future);
      },
      children: [
        PageHeader(
          title: l10n.navFeatured,
          subtitle: l10n.featuredSubtitle,
          actions: [AppButton(label: l10n.featuredNew, icon: LucideIcons.plus, onPressed: openForm)],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final f in FeaturedStates.filters)
              ChoiceChip(
                label: Text(l10n.featuredFilter(f)),
                selected: f == filter,
                onSelected: (_) => ref.read(featuredStateProvider.notifier).select(f),
              ),
          ],
        ),
        switch (featured) {
          AsyncValue(:final value?) => AppTable<FeaturedModel>(
            items: value,
            isRefreshing: featured.isLoading,
            emptyMessage: l10n.featuredEmpty,
            onRowTap: openForm,
            columns: [
              TableColumnDef(
                label: l10n.featuredContent,
                flex: 3,
                cell: (f) => Text(
                  f.content?.title ?? l10n.commonUnknown,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              TableColumnDef(
                label: l10n.commonStatus,
                flex: 2,
                cell: (f) => StatusBadge(l10n.featuredState(f.state), tone: FeaturedStates.tone(f.state)),
              ),
              TableColumnDef(label: l10n.featuredStartsAt, flex: 2, cell: (f) => Text(f.startsAt.toDateTime())),
              TableColumnDef(
                label: l10n.featuredEndsAt,
                flex: 2,
                cell: (f) => Text(f.endsAt.toDateTime(l10n.featuredNoEnd)),
              ),
              TableColumnDef(
                label: l10n.featuredPosition,
                cell: (f) => Row(
                  children: [
                    Text('${f.position}'),
                    if (f.isPinned) ...[
                      Spacers.sm,
                      Tooltip(message: l10n.featuredPinned, child: const Icon(LucideIcons.pin, size: 16)),
                    ],
                  ],
                ),
              ),
            ],
            actionBuilder: (f) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: l10n.commonEdit,
                  icon: const Icon(LucideIcons.pencil, size: 18),
                  onPressed: () => openForm(f),
                ),
                IconButton(
                  tooltip: l10n.commonRemove,
                  icon: Icon(LucideIcons.trash2, size: 18, color: context.colors.error),
                  onPressed: () => remove(f),
                ),
              ],
            ),
          ),
          AsyncValue(:final error?) => ErrorView(error: error, onRetry: () => ref.invalidate(featuredProvider)),
          _ => const LoadingView(),
        },
      ],
    );
  }
}
