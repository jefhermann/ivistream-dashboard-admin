import 'package:auto_route/auto_route.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/presentation/widgets/widgets.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

@RoutePage()
class ProducersScreen extends HookConsumerWidget {
  const ProducersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final producers = ref.watch(producersProvider);
    final query = ref.watch(producersQueryProvider);
    final queryNotifier = ref.read(producersQueryProvider.notifier);
    final searchResetKey = useState(0);

    // Garde le contrôleur en vie (dialogues compris) et affiche ses erreurs.
    ref.listen(producersControllerProvider, (_, next) {
      if (next.hasError && !next.isLoading) context.showError(next.error!.toLocalizedMessage(context));
    });

    Future<void> toggleVerify(AdminProducerModel producer) async {
      final verify = !producer.isVerified;
      await ref
          .read(producersControllerProvider.notifier)
          .updateProducer(producer.id, ProducerRequestModel(isVerified: verify));
      if (context.mounted && !ref.read(producersControllerProvider).hasError) {
        context.showSuccess(verify ? l10n.producersVerifiedSuccess : l10n.producersUnverifiedSuccess);
      }
    }

    final toolbar = Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SearchField(
          key: ValueKey(searchResetKey.value),
          initialValue: query.search,
          hint: l10n.producersSearchHint,
          width: context.isMobile ? double.infinity : 320,
          onChanged: queryNotifier.search,
        ),
        if (query.search != null)
          AppButton.ghost(
            label: l10n.commonClearFilters,
            icon: LucideIcons.x,
            compact: true,
            onPressed: () {
              queryNotifier.search(null);
              searchResetKey.value++;
            },
          ),
      ],
    );

    final page = producers.value;
    return PageBody(
      onRefresh: () async {
        ref.invalidate(producersProvider);
        await ref.read(producersProvider.future);
      },
      children: [
        PageHeader(
          title: l10n.producersTitle,
          subtitle: page == null ? l10n.producersSubtitle : l10n.commonTotalItems(page.pagination.total),
          actions: [
            AppButton(
              label: context.isMobile ? l10n.commonAdd : l10n.producersAdd,
              icon: LucideIcons.plus,
              onPressed: () => ProducerFormDialog.show(context),
            ),
          ],
        ),
        if (producers.hasError && page == null)
          AppCard(
            child: Column(
              children: [
                toolbar,
                ErrorView(error: producers.error!, onRetry: () => ref.invalidate(producersProvider)),
              ],
            ),
          )
        else if (page == null)
          AppCard(child: Column(children: [toolbar, const LoadingView()]))
        else if (context.isMobile)
          _ProducersCards(
            page: page,
            toolbar: toolbar,
            isRefreshing: producers.isLoading,
            onPageChanged: queryNotifier.goToPage,
          )
        else
          AppTable<AdminProducerModel>(
            toolbar: toolbar,
            items: page.items,
            pagination: page.pagination,
            onPageChanged: queryNotifier.goToPage,
            isRefreshing: producers.isLoading,
            emptyMessage: l10n.producersEmpty,
            onRowTap: (p) => ProducerDetailsDialog.show(context, p.id),
            columns: [
              TableColumnDef(
                label: l10n.producersColumnProducer,
                flex: 3,
                cell: (p) => _ProducerIdentity(producer: p),
              ),
              TableColumnDef(
                label: l10n.commonCountry,
                flex: 2,
                cell: (p) => Text(p.countryCode.or('—'), style: context.textTheme.bodyMedium),
              ),
              TableColumnDef(
                label: l10n.producersColumnVerified,
                flex: 2,
                cell: (p) => _VerifiedBadge(producer: p),
              ),
              TableColumnDef(
                label: l10n.commonCreatedAt,
                flex: 2,
                cell: (p) => Text(p.createdAt.toShortDate(), style: context.textTheme.bodySmall),
              ),
            ],
            actionBuilder: (p) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: l10n.commonEdit,
                  onPressed: () => ProducerFormDialog.show(context, producer: p),
                  icon: Icon(LucideIcons.pencil, size: 18, color: context.colors.primary),
                ),
                IconButton(
                  tooltip: p.isVerified ? l10n.producersUnverify : l10n.producersVerify,
                  onPressed: () => toggleVerify(p),
                  icon: Icon(
                    p.isVerified ? LucideIcons.shieldOff : LucideIcons.shieldCheck,
                    size: 18,
                    color: p.isVerified ? StatusTone.danger.color : StatusTone.success.color,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ProducerIdentity extends StatelessWidget {
  const _ProducerIdentity({required this.producer});

  final AdminProducerModel producer;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      ProducerLogo(producer: producer),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              producer.name,
              style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
            if (producer.description.trimmedOrNull != null)
              Text(
                producer.description!,
                style: context.textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
    ],
  );
}

class _VerifiedBadge extends StatelessWidget {
  const _VerifiedBadge({required this.producer});

  final AdminProducerModel producer;

  @override
  Widget build(BuildContext context) => StatusBadge(
    producer.isVerified ? context.l10n.producersVerified : context.l10n.producersNotVerified,
    tone: producer.isVerified ? StatusTone.success : StatusTone.neutral,
    icon: producer.isVerified ? LucideIcons.badgeCheck : null,
  );
}

/// Liste en cartes pour les petits écrans.
class _ProducersCards extends StatelessWidget {
  const _ProducersCards({
    required this.page,
    required this.toolbar,
    required this.isRefreshing,
    required this.onPageChanged,
  });

  final Paginated<AdminProducerModel> page;
  final Widget toolbar;
  final bool isRefreshing;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppCard(child: toolbar),
      SizedBox(height: 2, child: isRefreshing ? const LinearProgressIndicator(minHeight: 2) : null),
      Spacers.sm,
      if (page.items.isEmpty)
        AppCard(
          child: EmptyView(message: context.l10n.producersEmpty, icon: LucideIcons.building2),
        )
      else
        for (final producer in page.items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              padding: const EdgeInsets.all(16),
              onTap: () => ProducerDetailsDialog.show(context, producer.id),
              child: Row(
                children: [
                  Expanded(child: _ProducerIdentity(producer: producer)),
                  const SizedBox(width: 8),
                  _VerifiedBadge(producer: producer),
                  IconButton(
                    tooltip: context.l10n.commonEdit,
                    onPressed: () => ProducerFormDialog.show(context, producer: producer),
                    icon: const Icon(LucideIcons.pencil, size: 18),
                  ),
                ],
              ),
            ),
          ),
      if (page.pagination.totalPages > 1)
        Card(
          child: PaginationBar(pagination: page.pagination, onPageChanged: onPageChanged),
        ),
    ],
  );
}
