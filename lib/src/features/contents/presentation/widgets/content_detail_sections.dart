import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/app/theme/theme.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/widgets/content_labels.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/widgets/content_poster.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/widgets/episode_dialogs.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/widgets/video_dialogs.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/widgets/video_markers_dialog.dart';
import 'package:ivistream_dashboard_admin/src/features/person/person.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Statistiques d'audience.
class ContentStatsSection extends ConsumerWidget {
  const ContentStatsSection({super.key, required this.contentId});

  final String contentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final stats = ref.watch(contentStatsProvider(contentId));
    return switch (stats) {
      AsyncValue(:final value?) => ResponsiveGrid(
        minItemWidth: 200,
        children: [
          StatCard(
            icon: LucideIcons.eye,
            label: l10n.contentsStatViews,
            value: AmountUtil.format(value.totalViews),
            color: AppColors.violet,
          ),
          StatCard(
            icon: LucideIcons.clock,
            label: l10n.contentsStatWatchTime,
            value: AmountUtil.duration(value.totalWatchMinutes.round()),
            subtitle: l10n.contentsStatAverage(AmountUtil.duration(value.averageWatchMinutes.round())),
            color: AppColors.pink,
          ),
          StatCard(
            icon: LucideIcons.users,
            label: l10n.contentsStatViewers,
            value: AmountUtil.format(value.uniqueViewers),
            color: AppColors.brand,
          ),
          StatCard(
            icon: LucideIcons.circleCheck,
            label: l10n.contentsStatCompletion,
            // L'API renvoie un ratio 0..1.
            value: AmountUtil.percent(value.completionRate * 100, decimals: 0),
            color: AppColors.success,
          ),
        ],
      ),
      AsyncValue(:final error?) => ErrorView(
        error: error,
        compact: true,
        onRetry: () => ref.invalidate(contentStatsProvider(contentId)),
      ),
      _ => const LoadingView(),
    };
  }
}

/// Informations générales.
class ContentInfoSection extends StatelessWidget {
  const ContentInfoSection({super.key, required this.content});

  final AdminContentModel content;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      title: l10n.contentsSectionInfo,
      icon: LucideIcons.info,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InfoRow(l10n.contentsProducer, content.producer?.name ?? l10n.commonUnknown),
          InfoRow(l10n.contentsType, l10n.contentType(content.type)),
          InfoRow(l10n.contentsAccess, l10n.contentAccess(content.access)),
          InfoRow(l10n.contentsMaturity, l10n.contentMaturity(content.maturity)),
          InfoRow(l10n.contentsReleaseYear, content.releaseYear?.toString() ?? '—'),
          if (content.rentalDurationHours != null)
            InfoRow(l10n.contentsRentalDuration, '${content.rentalDurationHours} h'),
          InfoRow(l10n.contentsOriginCountry, content.country?.name ?? '—'),
          InfoRow(l10n.commonCreatedAt, content.createdAt.toShortDate()),
          if (content.publishedAt != null)
            InfoRow(
              content.isScheduled ? l10n.contentsScheduledFor : l10n.contentsPublishedAt,
              content.isScheduled ? content.publishedAt.toDateTime() : content.publishedAt.toShortDate(),
            ),
          if (content.description?.trim().isNotEmpty ?? false) ...[
            Spacers.md,
            Text(l10n.contentsSynopsis, style: context.textTheme.titleSmall),
            Spacers.sm,
            Text(
              content.description!,
              style: context.textTheme.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
            ),
          ],
          if (content.genres?.isNotEmpty ?? false) ...[
            Spacers.md,
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final g in content.genres!) StatusBadge(g.name ?? '', tone: StatusTone.primary, dot: false),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Réalisateurs et acteurs.
class ContentCastSection extends StatelessWidget {
  const ContentCastSection({super.key, required this.content});

  final AdminContentModel content;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (content.directors.isEmpty && content.actors.isEmpty) return const SizedBox.shrink();

    Widget people(String title, List<PersonModel> list) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: context.textTheme.titleSmall),
        Spacers.sm,
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in list)
              Chip(
                avatar: AppAvatar(name: p.name ?? '?', imageUrl: p.photoUrl, size: 24),
                label: Text(p.name ?? l10n.commonUnknown),
              ),
          ],
        ),
      ],
    );

    return AppCard(
      title: l10n.contentsSectionCast,
      icon: LucideIcons.users,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (content.directors.isNotEmpty) people(l10n.contentsDirectors, content.directors),
          if (content.directors.isNotEmpty && content.actors.isNotEmpty) Spacers.md,
          if (content.actors.isNotEmpty) people(l10n.contentsActors, content.actors),
        ],
      ),
    );
  }
}

/// Revenus reversés.
class ContentRevenueSection extends ConsumerWidget {
  const ContentRevenueSection({super.key, required this.contentId});

  final String contentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final payouts = ref.watch(contentPayoutsProvider(contentId));
    return AppCard(
      title: l10n.contentsSectionRevenue,
      icon: LucideIcons.handCoins,
      child: switch (payouts) {
        AsyncValue(hasValue: true, :final value) when value == null || value.details.isEmpty => EmptyView(
          message: l10n.contentsNoRevenue,
          icon: LucideIcons.wallet,
          compact: true,
        ),
        AsyncValue(hasValue: true, :final value) => _PayoutSummary(summary: value!),
        AsyncValue(:final error?) => ErrorView(
          error: error,
          compact: true,
          onRetry: () => ref.invalidate(contentPayoutsProvider(contentId)),
        ),
        _ => const LoadingView(),
      },
    );
  }
}

class _PayoutSummary extends StatelessWidget {
  const _PayoutSummary({required this.summary});

  final ContentPayoutSummaryModel summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget metric(String label, String value, Color color) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: context.textTheme.titleLarge?.copyWith(color: color)),
        Text(label, style: context.textTheme.bodySmall),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 32,
          runSpacing: 16,
          children: [
            metric(l10n.contentsTotalEarned, AmountUtil.money(summary.totalRevenue), AppColors.success),
            metric(l10n.contentsStatWatchTime, AmountUtil.duration(summary.totalWatchMinutes), AppColors.violet),
            metric(l10n.contentsRentals, AmountUtil.format(summary.totalRentals), AppColors.warning),
          ],
        ),
        Spacers.md,
        for (final d in summary.details)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        d.payout == null
                            ? l10n.contentsUnknownPeriod
                            : '${l10n.payoutSource(d.payout!.source)} · '
                                  '${d.payout!.periodStart.toShortDate()} → ${d.payout!.periodEnd.toShortDate()}',
                        style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        l10n.contentsPayoutLine(AmountUtil.format(d.watchMinutes), AmountUtil.format(d.rentalCount)),
                        style: context.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  AmountUtil.money(d.revenueShare, d.payout?.currency ?? 'XOF'),
                  style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: AppColors.success),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _VideoRow extends StatelessWidget {
  const _VideoRow({
    required this.thumbnailUrl,
    required this.title,
    required this.status,
    this.subtitle,
    this.actions = const [],
  });

  final String? thumbnailUrl;
  final String title;
  final String? subtitle;
  final String? status;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final badge = StatusBadge(context.l10n.videoStatus(status), tone: ContentTones.video(status));
    // Sur mobile, statut et actions passent sous le titre.
    final stacked = context.isMobile;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          VideoThumbnail(url: thumbnailUrl),
          Spacers.md,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                if (subtitle != null) Text(subtitle!, style: context.textTheme.bodySmall),
                if (stacked) Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [badge, ...actions]),
              ],
            ),
          ),
          if (!stacked) ...[badge, ...actions],
        ],
      ),
    );
  }
}

/// Ouvre l'édition des marqueurs (intro, générique).
class _MarkersButton extends StatelessWidget {
  const _MarkersButton({required this.videoId, required this.title});

  final String videoId;
  final String title;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.l10n.contentsMarkers,
    icon: const Icon(LucideIcons.timer, size: 18),
    onPressed: () => showVideoMarkersDialog(context, videoId: videoId, title: title),
  );
}

/// Vidéo principale (film, documentaire, court-métrage).
class ContentMainVideoSection extends ConsumerWidget {
  const ContentMainVideoSection({super.key, required this.content});

  final AdminContentModel content;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final id = content.id ?? '';
    final videos = ref.watch(contentVideosProvider(id));
    final main = videos.value?.where((v) => v.isMain).toList() ?? const <ContentVideoModel>[];

    return AppCard(
      title: l10n.contentsMainVideo,
      icon: LucideIcons.film,
      trailing: AppButton.ghost(
        label: main.isEmpty ? l10n.contentsAddVideo : l10n.uploadReplace,
        icon: LucideIcons.upload,
        compact: true,
        onPressed: () => showMainVideoDialog(context, contentId: id, contentTitle: content.title ?? ''),
      ),
      child: switch (videos) {
        AsyncValue(hasValue: true) when main.isEmpty => EmptyView(
          message: l10n.contentsNoVideo,
          icon: LucideIcons.videoOff,
          compact: true,
        ),
        AsyncValue(hasValue: true) => Column(
          children: [
            for (final v in main)
              _VideoRow(
                thumbnailUrl: v.thumbnailUrl,
                title: v.title?.trim().isNotEmpty ?? false ? v.title! : l10n.videoRole(v.role),
                subtitle: [formatVideoDuration(v.duration), ?v.resolution].join(' · '),
                status: v.status,
                actions: [
                  if (v.isReady && v.videoId != null)
                    _MarkersButton(videoId: v.videoId!, title: v.title ?? content.title ?? ''),
                ],
              ),
          ],
        ),
        AsyncValue(:final error?) => ErrorView(
          error: error,
          compact: true,
          onRetry: () => ref.invalidate(contentVideosProvider(id)),
        ),
        _ => const LoadingView(),
      },
    );
  }
}

/// Bandes-annonces et aperçus (tous types de contenus).
class ContentPromoVideosSection extends ConsumerWidget {
  const ContentPromoVideosSection({super.key, required this.contentId});

  final String contentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final videos = ref.watch(contentVideosProvider(contentId));

    Widget group(String title, String role, List<ContentVideoModel> items) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(title, style: context.textTheme.titleSmall)),
            AppButton.ghost(
              label: l10n.commonAdd,
              icon: LucideIcons.plus,
              compact: true,
              onPressed: () => showPromoVideoDialog(context, contentId: contentId, role: role),
            ),
          ],
        ),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(l10n.contentsNoVideo, style: context.textTheme.bodySmall),
          )
        else
          for (final v in items)
            _VideoRow(
              thumbnailUrl: v.thumbnailUrl,
              title: v.title?.trim().isNotEmpty ?? false ? v.title! : l10n.videoRole(v.role),
              subtitle: formatVideoDuration(v.duration),
              status: v.status,
            ),
      ],
    );

    return AppCard(
      title: l10n.contentsSectionPromo,
      icon: LucideIcons.clapperboard,
      child: switch (videos) {
        AsyncValue(:final value?) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            group(l10n.contentsTrailers, 'trailer', value.where((v) => v.role == 'trailer').toList()),
            const Divider(height: 32),
            group(l10n.contentsPreviews, 'preview', value.where((v) => v.role == 'preview').toList()),
          ],
        ),
        AsyncValue(:final error?) => ErrorView(
          error: error,
          compact: true,
          onRetry: () => ref.invalidate(contentVideosProvider(contentId)),
        ),
        _ => const LoadingView(),
      },
    );
  }
}

/// Saisons et épisodes d'une série.
class ContentSeasonsSection extends ConsumerWidget {
  const ContentSeasonsSection({super.key, required this.content});

  final AdminContentModel content;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final contentId = content.id ?? '';
    // `/seasons` ne renvoie pas l'id des vidéos : on le prend dans le détail.
    final videoIds = {
      for (final s in content.seasons ?? const <SeasonModel>[])
        for (final e in s.episodes ?? const <EpisodeModel>[]) e.id: e.videoId,
    };
    final seasons = ref.watch(contentSeasonsProvider(contentId));
    final list = [...?seasons.value]..sort((a, b) => (a.number ?? 0).compareTo(b.number ?? 0));
    final nextNumber = list.isEmpty ? 1 : (list.last.number ?? list.length) + 1;

    return AppCard(
      title: l10n.contentsSectionSeasons,
      icon: LucideIcons.layers,
      trailing: AppButton.ghost(
        label: l10n.contentsAddSeason,
        icon: LucideIcons.plus,
        compact: true,
        onPressed: () => showAddSeasonDialog(context, contentId: contentId, nextNumber: nextNumber),
      ),
      child: switch (seasons) {
        AsyncValue(hasValue: true) when list.isEmpty => EmptyView(
          message: l10n.contentsNoSeason,
          icon: LucideIcons.layers,
          compact: true,
        ),
        AsyncValue(hasValue: true) => Column(
          children: [for (final s in list) _SeasonTile(contentId: contentId, season: s, videoIds: videoIds)],
        ),
        AsyncValue(:final error?) => ErrorView(
          error: error,
          compact: true,
          onRetry: () => ref.invalidate(contentSeasonsProvider(contentId)),
        ),
        _ => const LoadingView(),
      },
    );
  }
}

class _SeasonTile extends StatelessWidget {
  const _SeasonTile({required this.contentId, required this.season, required this.videoIds});

  final String contentId;
  final SeasonModel season;

  /// Id d'épisode → id de vidéo.
  final Map<String?, String?> videoIds;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final episodes = [...?season.episodes]..sort((a, b) => (a.number ?? 0).compareTo(b.number ?? 0));
    final number = season.number ?? 0;
    final nextEpisode = episodes.isEmpty ? 1 : (episodes.last.number ?? episodes.length) + 1;

    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(left: 8, bottom: 8),
        leading: CircleAvatar(
          radius: 16,
          backgroundColor: context.colors.primary.withValues(alpha: .1),
          child: Text(
            '$number',
            style: TextStyle(color: context.colors.primary, fontWeight: FontWeight.w700),
          ),
        ),
        title: Text(
          season.title?.trim().isNotEmpty ?? false ? season.title! : l10n.contentsSeasonLabel(number),
          style: context.textTheme.titleSmall,
        ),
        subtitle: Text(l10n.contentsEpisodeCount(episodes.length), style: context.textTheme.bodySmall),
        children: [
          for (final e in episodes)
            _VideoRow(
              thumbnailUrl: e.thumbnailUrl,
              title: '${e.number ?? '?'}. ${e.title ?? ''}',
              subtitle: _episodeSubtitle(context, e),
              status: e.videoStatus,
              actions: [
                if (e.videoStatus == null || e.videoStatus == 'failed')
                  IconButton(
                    tooltip: l10n.contentsAddVideo,
                    icon: const Icon(LucideIcons.upload, size: 18),
                    onPressed: () => showEpisodeVideoDialog(
                      context,
                      contentId: contentId,
                      seasonNumber: number,
                      nextEpisodeNumber: nextEpisode,
                      episode: e,
                    ),
                  ),
                if (e.videoStatus == 'ready' && videoIds[e.id] != null)
                  _MarkersButton(videoId: videoIds[e.id]!, title: e.title ?? ''),
                IconButton(
                  tooltip: l10n.commonEdit,
                  icon: const Icon(LucideIcons.pencil, size: 18),
                  onPressed: () => showEditEpisodeDialog(context, contentId: contentId, episode: e),
                ),
              ],
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 8,
              children: [
                AppButton.ghost(
                  label: l10n.contentsAddEpisode,
                  icon: LucideIcons.plus,
                  compact: true,
                  onPressed: () => showEpisodeVideoDialog(
                    context,
                    contentId: contentId,
                    seasonId: season.id,
                    seasonNumber: number,
                    nextEpisodeNumber: nextEpisode,
                  ),
                ),
                AppButton.ghost(
                  label: l10n.contentsEditSeason,
                  icon: LucideIcons.pencil,
                  compact: true,
                  onPressed: () => showEditSeasonDialog(context, contentId: contentId, season: season),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String? _episodeSubtitle(BuildContext context, EpisodeModel episode) {
    final availableAt = episode.availableAt.toDateOrNull;
    final parts = [
      if (episode.duration != null) formatVideoDuration(episode.duration),
      if (availableAt != null && availableAt.isAfter(DateTime.now()))
        context.l10n.contentsAvailableFrom(availableAt.dateTime),
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }
}
