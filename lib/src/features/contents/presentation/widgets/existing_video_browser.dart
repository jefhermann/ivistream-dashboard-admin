import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/contents/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/widgets/content_labels.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/widgets/content_poster.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Vidéos déjà disponibles : bibliothèque IviStream et compte Mux.
///
/// [onSelect] fourni → mode sélection (bouton « Utiliser »).
/// Sinon → mode gestion (import des assets Mux).
class ExistingVideoBrowser extends HookWidget {
  const ExistingVideoBrowser({super.key, this.onSelect, this.pageSize = 20});

  final ValueChanged<ExistingVideoRef>? onSelect;
  final int pageSize;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final showMux = useState(false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: false, icon: const Icon(LucideIcons.library), label: Text(l10n.contentsLibrary)),
            ButtonSegment(value: true, icon: const Icon(LucideIcons.cloud), label: Text(l10n.contentsMuxAssets)),
          ],
          selected: {showMux.value},
          onSelectionChanged: (s) => showMux.value = s.first,
        ),
        Spacers.md,
        if (showMux.value) _MuxList(onSelect: onSelect) else _LibraryList(onSelect: onSelect, pageSize: pageSize),
      ],
    );
  }
}

class _LibraryList extends HookConsumerWidget {
  const _LibraryList({required this.onSelect, required this.pageSize});

  final ValueChanged<ExistingVideoRef>? onSelect;
  final int pageSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final query = useState(PageQuery(limit: pageSize));
    final videos = ref.watch(videoLibraryProvider(query.value));
    final isBusy = ref.watch(contentsControllerProvider.select((s) => s.isLoading));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SearchField(hint: l10n.contentsSearchHint, onChanged: (v) => query.value = query.value.withSearch(v)),
        Spacers.sm,
        switch (videos) {
          AsyncValue(:final value?) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (value.items.isEmpty)
                EmptyView(
                  message: query.value.search == null ? l10n.contentsLibraryEmpty : l10n.commonNoResults,
                  icon: LucideIcons.videoOff,
                  compact: true,
                ),
              for (final v in value.items)
                _VideoTile(
                  thumbnailUrl: v.thumbnailUrl,
                  title: v.title,
                  details: [formatVideoDuration(v.duration), ?v.resolution, v.createdAt.toShortDate()],
                  note: v.usedBy.isEmpty ? l10n.contentsVideoUnused : l10n.contentsVideoUsedBy(v.usedBy.join(', ')),
                  trailing: onSelect == null
                      ? null
                      : AppButton.secondary(
                          label: l10n.contentsUseVideo,
                          compact: true,
                          onPressed: isBusy ? null : () => onSelect!(ExistingVideoRef.library(v.id)),
                        ),
                ),
              if (value.pagination.totalPages > 1)
                PaginationBar(
                  pagination: value.pagination,
                  onPageChanged: (page) => query.value = query.value.withPage(page),
                ),
            ],
          ),
          AsyncValue(:final error?) => ErrorView(
            error: error,
            compact: true,
            onRetry: () => ref.invalidate(videoLibraryProvider(query.value)),
          ),
          _ => const LoadingView(),
        },
      ],
    );
  }
}

class _MuxList extends ConsumerWidget {
  const _MuxList({required this.onSelect});

  final ValueChanged<ExistingVideoRef>? onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final assets = ref.watch(muxAssetsProvider);
    final isBusy = ref.watch(contentsControllerProvider.select((s) => s.isLoading));

    Future<void> import(MuxAssetModel asset) async {
      final ok = await ref.read(contentsControllerProvider.notifier).importMuxAsset(asset.assetId);
      if (ok && context.mounted) context.showSuccess(l10n.contentsVideoImported);
    }

    Widget trailing(MuxAssetModel asset) {
      if (!asset.isReady) {
        final failed = asset.status == 'errored';
        return StatusBadge(
          failed ? l10n.contentsVideoFailed : l10n.contentsVideoProcessing,
          tone: failed ? StatusTone.danger : StatusTone.info,
        );
      }
      if (onSelect != null) {
        return AppButton.secondary(
          label: l10n.contentsUseVideo,
          compact: true,
          // L'API importe l'asset à la volée s'il n'est pas dans la bibliothèque.
          onPressed: isBusy ? null : () => onSelect!(ExistingVideoRef.mux(asset.assetId)),
        );
      }
      if (asset.isImported) return StatusBadge(l10n.contentsVideoAlreadyImported, tone: StatusTone.success);
      return AppButton.secondary(
        label: l10n.contentsImportVideo,
        icon: LucideIcons.download,
        compact: true,
        onPressed: isBusy ? null : () => import(asset),
      );
    }

    return switch (assets) {
      AsyncValue(:final value?) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (value.items.isEmpty)
            EmptyView(message: l10n.contentsLibraryEmpty, icon: LucideIcons.videoOff, compact: true),
          for (final a in value.items)
            _VideoTile(
              thumbnailUrl: a.thumbnailUrl,
              title: a.title ?? a.assetId,
              details: [formatVideoDuration(a.duration), ?a.resolution, a.createdAt.toShortDate()],
              trailing: trailing(a),
            ),
          if (value.hasMore)
            Center(
              child: AppButton.ghost(
                label: l10n.contentsLoadMore,
                isLoading: value.isLoadingMore,
                onPressed: () async {
                  final failure = await ref.read(muxAssetsProvider.notifier).loadMore();
                  if (failure != null && context.mounted) context.showError(failure.toLocalizedMessage(context));
                },
              ),
            ),
        ],
      ),
      AsyncValue(:final error?) => ErrorView(
        error: error,
        compact: true,
        onRetry: () => ref.invalidate(muxAssetsProvider),
      ),
      _ => const LoadingView(),
    };
  }
}

class _VideoTile extends StatelessWidget {
  const _VideoTile({required this.thumbnailUrl, required this.title, required this.details, this.note, this.trailing});

  final String? thumbnailUrl;
  final String? title;
  final List<String> details;
  final String? note;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        VideoThumbnail(url: thumbnailUrl),
        Spacers.md,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.or(context.l10n.commonUnknown),
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(details.join(' · '), style: context.textTheme.bodySmall),
              if (note != null)
                Text(note!, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.textTheme.bodySmall),
            ],
          ),
        ),
        if (trailing != null) ...[Spacers.sm, trailing!],
      ],
    ),
  );
}
