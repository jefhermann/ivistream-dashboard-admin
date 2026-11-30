import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/app/router/app_router.gr.dart';
import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/widgets/widgets.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

@RoutePage()
class ContentsScreen extends ConsumerWidget {
  const ContentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final contents = ref.watch(contentsProvider);
    final filter = ref.watch(contentsFilterProvider);
    final filterNotifier = ref.read(contentsFilterProvider.notifier);

    ref.listen(contentsControllerProvider, (_, next) {
      if (next case AsyncError(:final error)) context.showError(error.toLocalizedMessage(context));
    });

    void openDetail(AdminContentModel c) {
      if (c.id != null) unawaited(context.router.push(ContentDetailRoute(contentId: c.id!)));
    }

    final toolbar = Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SearchField(
          width: context.isMobile ? double.infinity : 300,
          initialValue: filter.search,
          hint: l10n.contentsSearchHint,
          onChanged: filterNotifier.search,
        ),
        _FilterMenu(
          label: l10n.commonStatus,
          value: filter.status,
          options: {for (final s in ContentOptions.statuses) s: l10n.contentStatus(s)},
          onChanged: filterNotifier.setStatus,
        ),
        _FilterMenu(
          label: l10n.contentsType,
          value: filter.type,
          options: {for (final t in ContentOptions.types) t: l10n.contentType(t)},
          onChanged: filterNotifier.setType,
        ),
        if (filter.hasFilters)
          TextButton.icon(
            onPressed: filterNotifier.reset,
            icon: const Icon(LucideIcons.x, size: 16),
            label: Text(l10n.commonClearFilters),
          ),
      ],
    );

    return PageBody(
      onRefresh: () async {
        ref.invalidate(contentsProvider);
        await ref.read(contentsProvider.future);
      },
      children: [
        PageHeader(
          title: l10n.navContents,
          subtitle: contents.value == null
              ? l10n.commonLoading
              : l10n.commonTotalItems(contents.value!.pagination.total),
          actions: [
            AppButton(
              label: l10n.contentsNew,
              icon: LucideIcons.plus,
              onPressed: () => context.router.push(const AddContentRoute()),
            ),
          ],
        ),
        switch (contents) {
          AsyncValue(:final value?) when context.isMobile => _MobileList(
            toolbar: toolbar,
            page: value,
            isRefreshing: contents.isLoading,
            onTap: openDetail,
            onPageChanged: filterNotifier.goToPage,
          ),
          AsyncValue(:final value?) => AppTable<AdminContentModel>(
            toolbar: toolbar,
            items: value.items,
            pagination: value.pagination,
            onPageChanged: filterNotifier.goToPage,
            isRefreshing: contents.isLoading,
            emptyMessage: filter.hasFilters ? l10n.commonNoResults : l10n.contentsEmpty,
            onRowTap: openDetail,
            actionWidth: 110,
            actionBuilder: (c) => ContentStatusActions(content: c),
            columns: [
              TableColumnDef(
                label: l10n.contentsColumnContent,
                flex: 4,
                cell: (c) => Row(
                  children: [
                    ContentPoster(url: c.posterUrl),
                    Spacers.md,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.title ?? '',
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            c.producer?.name ?? l10n.commonUnknown,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              TableColumnDef(label: l10n.contentsType, flex: 2, cell: (c) => Text(l10n.contentType(c.type))),
              TableColumnDef(
                label: l10n.commonStatus,
                flex: 2,
                cell: (c) => StatusBadge(l10n.contentStatus(c.status), tone: DomainTones.contentStatus(c.status)),
              ),
              TableColumnDef(
                label: l10n.contentsAccess,
                flex: 2,
                cell: (c) => StatusBadge(l10n.contentAccess(c.access), tone: ContentTones.access(c.access), dot: false),
              ),
              TableColumnDef(label: l10n.commonCreatedAt, flex: 2, cell: (c) => Text(c.createdAt.toShortDate())),
            ],
          ),
          AsyncValue(:final error?) => ErrorView(error: error, onRetry: () => ref.invalidate(contentsProvider)),
          _ => const LoadingView(),
        },
      ],
    );
  }
}

class _MobileList extends ConsumerWidget {
  const _MobileList({
    required this.toolbar,
    required this.page,
    required this.isRefreshing,
    required this.onTap,
    required this.onPageChanged,
  });

  final Widget toolbar;
  final Paginated<AdminContentModel> page;
  final bool isRefreshing;
  final ValueChanged<AdminContentModel> onTap;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(padding: const EdgeInsets.all(12), child: toolbar),
        if (isRefreshing) const LinearProgressIndicator(minHeight: 2),
        Spacers.md,
        if (page.items.isEmpty)
          EmptyView(message: l10n.contentsEmpty, icon: LucideIcons.clapperboard)
        else
          for (final c in page.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                padding: const EdgeInsets.all(12),
                onTap: () => onTap(c),
                child: Row(
                  children: [
                    ContentPoster(url: c.posterUrl, width: 48),
                    Spacers.md,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.title ?? '',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.titleSmall,
                          ),
                          Text(
                            '${l10n.contentType(c.type)} · ${c.producer?.name ?? l10n.commonUnknown}',
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.bodySmall,
                          ),
                          Spacers.sm,
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              StatusBadge(l10n.contentStatus(c.status), tone: DomainTones.contentStatus(c.status)),
                              StatusBadge(
                                l10n.contentAccess(c.access),
                                tone: ContentTones.access(c.access),
                                dot: false,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    ContentStatusActions(content: c),
                  ],
                ),
              ),
            ),
        if (page.pagination.totalPages > 1)
          AppCard(
            padding: EdgeInsets.zero,
            child: PaginationBar(pagination: page.pagination, onPageChanged: onPageChanged),
          ),
      ],
    );
  }
}

/// Menu de filtre : re-sélectionner la valeur active l'efface.
class _FilterMenu extends StatelessWidget {
  const _FilterMenu({required this.label, required this.value, required this.options, required this.onChanged});

  final String label;
  final String? value;
  final Map<String, String> options;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final active = value != null;
    final color = active ? context.colors.primary : context.colors.onSurfaceVariant;
    return PopupMenuButton<String>(
      tooltip: label,
      onSelected: (v) => onChanged(v == value ? null : v),
      itemBuilder: (_) => [
        for (final e in options.entries)
          PopupMenuItem(
            value: e.key,
            child: Row(
              children: [
                SizedBox(width: 20, child: e.key == value ? Icon(LucideIcons.check, size: 16, color: color) : null),
                Spacers.sm,
                Text(e.value),
              ],
            ),
          ),
      ],
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: active ? context.colors.primary.withValues(alpha: .08) : context.colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: active ? context.colors.primary.withValues(alpha: .4) : context.colors.outline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.listFilter, size: 16, color: color),
            Spacers.sm,
            Text(
              active ? options[value] ?? label : label,
              style: TextStyle(color: color, fontWeight: FontWeight.w500),
            ),
            const SizedBox(width: 4),
            Icon(LucideIcons.chevronDown, size: 16, color: color),
          ],
        ),
      ),
    );
  }
}
