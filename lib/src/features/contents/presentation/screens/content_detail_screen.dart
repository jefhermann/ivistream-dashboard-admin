import 'package:auto_route/auto_route.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/app/router/app_router.gr.dart';
import 'package:ivistream_dashboard_admin/src/features/auth/auth.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/widgets/widgets.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

@RoutePage()
class ContentDetailScreen extends ConsumerWidget {
  const ContentDetailScreen({@PathParam('contentId') required this.contentId, super.key});

  final String contentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final detail = ref.watch(contentDetailsProvider(contentId));

    ref.listen(contentsControllerProvider, (_, next) {
      if (next case AsyncError(:final error)) context.showError(error.toLocalizedMessage(context));
    });

    final back = IconButton(
      tooltip: l10n.contentsBack,
      icon: const Icon(LucideIcons.arrowLeft),
      onPressed: () => context.router.maybePop(),
    );

    return switch (detail) {
      AsyncValue(:final value?) => PageBody(
        onRefresh: () async {
          ref
            ..invalidate(contentDetailsProvider(contentId))
            ..invalidate(contentStatsProvider(contentId))
            ..invalidate(contentVideosProvider(contentId))
            ..invalidate(contentSeasonsProvider(contentId))
            ..invalidate(contentPricesProvider(contentId))
            ..invalidate(contentAvailabilityProvider(contentId))
            ..invalidate(contentPayoutsProvider(contentId));
          await ref.read(contentDetailsProvider(contentId).future);
        },
        children: [
          PageHeader(
            leading: back,
            title: value.title ?? '',
            subtitle: '${l10n.contentType(value.type)} · ${value.producer?.name ?? l10n.commonUnknown}',
            actions: [
              AppButton.secondary(
                label: l10n.commonEdit,
                icon: LucideIcons.pencil,
                onPressed: () => context.router.push(EditContentRoute(contentId: contentId)),
              ),
              if (value.isScheduled)
                AppButton.danger(
                  label: l10n.contentsUnschedule,
                  icon: LucideIcons.calendarX,
                  onPressed: () => cancelContentSchedule(context, ref, value),
                ),
              if (!value.isPublished)
                AppButton(
                  label: value.isScheduled ? l10n.contentsReschedule : l10n.contentsPublish,
                  icon: LucideIcons.send,
                  onPressed: () => publishContent(context, ref, value),
                )
              else
                AppButton.danger(
                  label: l10n.contentsArchive,
                  icon: LucideIcons.archive,
                  onPressed: () => archiveContent(context, ref, value),
                ),
            ],
          ),
          if (context.isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 280, child: _Aside(content: value)),
                const SizedBox(width: 28),
                Expanded(child: _Sections(content: value)),
              ],
            )
          else ...[
            Center(
              child: SizedBox(width: 240, child: _Aside(content: value)),
            ),
            _Sections(content: value),
          ],
        ],
      ),
      AsyncValue(:final error?) => PageBody(
        children: [
          Align(alignment: Alignment.centerLeft, child: back),
          ErrorView(error: error, onRetry: () => ref.invalidate(contentDetailsProvider(contentId))),
        ],
      ),
      _ => const LoadingView(),
    };
  }
}

/// Colonne affiche + badges.
class _Aside extends StatelessWidget {
  const _Aside({required this.content});

  final AdminContentModel content;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ContentPoster(url: content.posterUrl, width: constraints.maxWidth, radius: 16),
          Spacers.md,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              StatusBadge(l10n.contentStatus(content.status), tone: DomainTones.contentStatus(content.status)),
              StatusBadge(l10n.contentAccess(content.access), tone: ContentTones.access(content.access), dot: false),
              if (content.maturity?.isNotEmpty ?? false)
                StatusBadge(l10n.contentMaturity(content.maturity), dot: false),
            ],
          ),
        ],
      ),
    );
  }
}

class _Sections extends ConsumerWidget {
  const _Sections({required this.content});

  final AdminContentModel content;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = content.id ?? '';
    final sections = <Widget>[
      ContentStatsSection(contentId: id),
      ContentInfoSection(content: content),
      ContentCastSection(content: content),
      if (content.isSeries) ContentSeasonsSection(content: content) else ContentMainVideoSection(content: content),
      ContentPromoVideosSection(contentId: id),
      ContentAvailabilitySection(content: content),
      ContentPricesSection(content: content),
      if (ref.watch(currentAdminProvider)?.role.canReadFinance ?? false) ContentRevenueSection(contentId: id),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < sections.length; i++) ...[if (i > 0) Spacers.lg, sections[i]],
      ],
    );
  }
}
