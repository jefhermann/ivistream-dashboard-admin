import 'package:auto_route/auto_route.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/person/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/person/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/person/presentation/widgets/widgets.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

@RoutePage()
class PersonScreen extends ConsumerWidget {
  const PersonScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final query = ref.watch(personQueryProvider);
    final persons = ref.watch(personsProvider);

    ref.listen(personControllerProvider, (_, next) {
      if (next.hasError && !next.isLoading) context.showError(next.error!.toLocalizedMessage(context));
    });

    Future<void> openForm([PersonModel? person]) async {
      final saved = await PersonFormDialog.show(context, person: person);
      if (saved && context.mounted) context.showSuccess(person == null ? l10n.personsCreated : l10n.personsUpdated);
    }

    Future<void> toggleActive(PersonModel person, bool value) async {
      // PUT : on renvoie la fiche complète pour ne rien écraser.
      final body = PersonModel(name: person.name, bio: person.bio, photoUrl: person.photoUrl, isActive: value);
      await ref.read(personControllerProvider.notifier).updatePerson(person.id ?? '', body);
      if (context.mounted && !ref.read(personControllerProvider).hasError) context.showSuccess(l10n.personsUpdated);
    }

    return PageBody(
      onRefresh: () async {
        ref.invalidate(personsProvider);
        await ref.read(personsProvider.future);
      },
      children: [
        PageHeader(
          title: l10n.personsTitle,
          subtitle: persons.hasValue ? l10n.personsSubtitle(persons.requireValue.pagination.total) : l10n.commonLoading,
          actions: [AppButton(label: l10n.personsNew, icon: LucideIcons.userPlus, onPressed: openForm)],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: SearchField(
            width: 380,
            initialValue: query.search,
            hint: l10n.personsSearch,
            onChanged: ref.read(personQueryProvider.notifier).search,
          ),
        ),
        switch (persons) {
          AsyncValue(:final value?) => AppTable<PersonModel>(
            items: value.items,
            pagination: value.pagination,
            onPageChanged: ref.read(personQueryProvider.notifier).goToPage,
            isRefreshing: persons.isLoading,
            emptyMessage: query.search == null ? l10n.personsEmpty : l10n.commonNoResults,
            minWidth: 720,
            onRowTap: openForm,
            columns: [
              TableColumnDef(
                label: l10n.commonName,
                flex: 2,
                cell: (p) => Row(
                  children: [
                    AppAvatar(name: p.name ?? '?', imageUrl: p.photoUrl),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name ?? '—',
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          if (p.role != null) Text(l10n.personRole(p.role), style: context.textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              TableColumnDef(
                label: l10n.personsBio,
                flex: 3,
                cell: (p) => Text(
                  p.bio.or('—'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall,
                ),
              ),
              TableColumnDef(
                label: l10n.commonStatus,
                cell: (p) => StatusBadge(
                  p.isActive ?? false ? l10n.commonActive : l10n.commonInactive,
                  tone: p.isActive ?? false ? StatusTone.success : StatusTone.neutral,
                ),
              ),
            ],
            actionBuilder: (p) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Switch(value: p.isActive ?? false, onChanged: (v) => toggleActive(p, v)),
                IconButton(
                  tooltip: l10n.commonEdit,
                  icon: const Icon(LucideIcons.pencil, size: 18),
                  onPressed: () => openForm(p),
                ),
              ],
            ),
          ),
          AsyncValue(:final error?) => ErrorView(error: error, onRetry: () => ref.invalidate(personsProvider)),
          _ => const LoadingView(),
        },
      ],
    );
  }
}
