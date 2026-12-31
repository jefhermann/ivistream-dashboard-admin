import 'dart:typed_data';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/misc.dart' show ProviderListenable;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_dropdown/multi_dropdown.dart';

import 'package:ivistream_dashboard_admin/src/features/content_gender/content_gender.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/widgets/content_labels.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/presentation/widgets/quick_person_dialog.dart';
import 'package:ivistream_dashboard_admin/src/features/country/country.dart';
import 'package:ivistream_dashboard_admin/src/features/person/person.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/producers.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Formulaire de création / modification d'un contenu.
///
/// [initial] non nul → mode édition (champs pré-remplis).
/// [onSubmit] renvoie `true` si l'enregistrement a réussi.
class ContentForm extends HookConsumerWidget {
  const ContentForm({super.key, required this.onSubmit, required this.onCancel, this.initial});

  final AdminContentModel? initial;
  final Future<bool> Function(CreateContentModel body) onSubmit;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final content = initial;
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final titleController = useTextEditingController(text: content?.title ?? '');
    final descriptionController = useTextEditingController(text: content?.description ?? '');
    final yearController = useTextEditingController(text: content?.releaseYear?.toString() ?? '');

    final rentalController = useTextEditingController(text: '${content?.rentalDurationHours ?? 72}');

    final type = useState<String?>(content?.type);
    final access = useState<String?>(content?.access);
    final maturity = useState<String?>(
      ContentOptions.maturities.contains(content?.maturity) ? content?.maturity : null,
    );
    final isGlobal = useState(content?.isGlobal ?? true);
    final producerIds = useState<List<String>>([?content?.producer?.id ?? content?.producerId]);
    final actorIds = useState<List<String>>([for (final p in content?.actors ?? const <PersonModel>[]) ?p.id]);
    final directorIds = useState<List<String>>([for (final p in content?.directors ?? const <PersonModel>[]) ?p.id]);
    final genreIds = useState<List<String>>([for (final g in content?.genres ?? const <ContentGenreModel>[]) ?g.id]);
    final countryCode = useState<String?>(content?.country?.code);
    final poster = useState<ImageUpload?>(null);
    final banner = useState<ImageUpload?>(null);
    final isSaving = useState(false);

    Future<void> submit() async {
      if (!(formKey.currentState?.validate() ?? false)) return;
      if (producerIds.value.isEmpty || type.value == null) return;
      isSaving.value = true;
      final body = CreateContentModel(
        producerId: producerIds.value.first,
        title: titleController.text.trim(),
        type: type.value!,
        description: descriptionController.text.trim(),
        access: access.value,
        maturity: maturity.value,
        releaseYear: int.tryParse(yearController.text),
        rentalDurationHours: int.tryParse(rentalController.text.trim()),
        // Le PUT remplace `metadata` : on renvoie l'existant pour ne pas l'effacer.
        metadata: content?.metadata,
        genreIds: genreIds.value,
        directors: directorIds.value,
        actors: actorIds.value,
        country: countryCode.value,
        isGlobal: isGlobal.value,
        poster: poster.value,
        banner: banner.value,
      );
      await onSubmit(body);
      if (context.mounted) isSaving.value = false;
    }

    Future<List<DropdownItem<String>>> searchPersons(String q) async {
      final persons = await _fetch<List<PersonModel>>(ref, personSearchProvider(q).future);
      return [
        for (final p in persons)
          if (p.id != null) DropdownItem(label: p.name ?? l10n.commonUnknown, value: p.id!),
      ];
    }

    ImageUpload? toUpload(Uint8List? bytes, String? name) =>
        bytes == null || name == null ? null : ImageUpload(bytes: bytes, filename: name);

    final fields = <Widget>[
      _Section(
        title: l10n.contentsSectionGeneral,
        icon: LucideIcons.fileText,
        children: [
          SearchDropdownField(
            label: l10n.contentsProducer,
            singleSelect: true,
            preSelectedItems: [if (content?.producer case final p?) DropdownItem(label: p.name, value: p.id)],
            onSelectionChange: (ids) => producerIds.value = ids,
            onSearch: (q) async {
              final producers = await _fetch<List<AdminProducerModel>>(ref, producerSearchProvider(q).future);
              return [for (final p in producers) DropdownItem(label: p.name, value: p.id)];
            },
          ),
          AppTextField(
            controller: titleController,
            label: l10n.contentsTitle,
            textCapitalization: TextCapitalization.sentences,
            validator: Validators.required(l10n.commonRequiredField),
          ),
          AppTextField(
            controller: descriptionController,
            label: l10n.contentsSynopsis,
            maxLines: 5,
            minLines: 3,
            textCapitalization: TextCapitalization.sentences,
            validator: Validators.required(l10n.commonRequiredField),
          ),
          _Row(
            children: [
              _Select(
                label: l10n.contentsType,
                value: type.value,
                options: {for (final t in ContentOptions.types) t: l10n.contentType(t)},
                onChanged: (v) => type.value = v,
              ),
              _Select(
                label: l10n.contentsAccess,
                value: access.value,
                options: {for (final a in ContentOptions.accesses) a: l10n.contentAccess(a)},
                onChanged: (v) => access.value = v,
              ),
              _Select(
                label: l10n.contentsMaturity,
                value: maturity.value,
                options: {for (final m in ContentOptions.maturities) m: l10n.contentMaturity(m)},
                onChanged: (v) => maturity.value = v,
              ),
            ],
          ),
          SearchDropdownField(
            label: l10n.navGenres,
            preSelectedItems: [
              for (final g in content?.genres ?? const <ContentGenreModel>[])
                if (g.id != null) DropdownItem(label: g.name ?? l10n.commonUnknown, value: g.id!),
            ],
            onSelectionChange: (ids) => genreIds.value = ids,
            onSearch: (q) async {
              final genres = await _fetch<List<GenreModel>>(ref, genreSearchProvider(q).future);
              return [
                for (final g in genres)
                  if (g.id != null) DropdownItem(label: g.name ?? l10n.commonUnknown, value: g.id!),
              ];
            },
          ),
        ],
      ),
      _Section(
        title: l10n.contentsSectionCast,
        icon: LucideIcons.users,
        trailing: TextButton.icon(
          onPressed: () => showQuickPersonDialog(context),
          icon: const Icon(LucideIcons.userRoundPlus, size: 16),
          label: Text(l10n.contentsNewPerson),
        ),
        children: [
          _Row(
            children: [
              SearchDropdownField(
                label: l10n.contentsDirectors,
                isRequired: false,
                preSelectedItems: [
                  for (final p in content?.directors ?? const <PersonModel>[])
                    if (p.id != null) DropdownItem(label: p.name ?? '', value: p.id!),
                ],
                onSelectionChange: (ids) => directorIds.value = ids,
                onSearch: searchPersons,
              ),
              SearchDropdownField(
                label: l10n.contentsActors,
                isRequired: false,
                preSelectedItems: [
                  for (final p in content?.actors ?? const <PersonModel>[])
                    if (p.id != null) DropdownItem(label: p.name ?? '', value: p.id!),
                ],
                onSelectionChange: (ids) => actorIds.value = ids,
                onSearch: searchPersons,
              ),
            ],
          ),
        ],
      ),
      _Section(
        title: l10n.contentsSectionDistribution,
        icon: LucideIcons.earth,
        children: [
          _Row(
            children: [
              AppTextField(
                controller: yearController,
                label: l10n.contentsReleaseYear,
                readOnly: true,
                prefixIcon: LucideIcons.calendar,
                onTap: () async {
                  final initialYear = int.tryParse(yearController.text);
                  final date = await pickYear(context, initial: initialYear == null ? null : DateTime(initialYear));
                  if (date != null) yearController.text = '${date.year}';
                },
              ),
              _Select<bool>(
                label: l10n.contentsAvailability,
                value: isGlobal.value,
                options: {true: l10n.contentsAvailabilityGlobal, false: l10n.contentsAvailabilityExclusive},
                onChanged: (v) => isGlobal.value = v ?? false,
              ),
              AppTextField(
                controller: rentalController,
                label: l10n.contentsRentalDurationHours,
                keyboardType: TextInputType.number,
                validator: Validators.integer(l10n.commonInvalidNumber, optional: false, min: 1),
              ),
              SearchDropdownField(
                label: l10n.contentsOriginCountry,
                singleSelect: true,
                isRequired: false,
                preSelectedItems: [
                  if (content?.country case CountryModel(:final code?, :final name))
                    DropdownItem(label: name ?? code, value: code),
                ],
                onSelectionChange: (ids) => countryCode.value = ids.isEmpty ? null : ids.first,
                onSearch: (q) async {
                  final countries = await _fetch<List<CountryModel>>(ref, countrySearchProvider(q).future);
                  return [
                    for (final c in countries)
                      if (c.code != null) DropdownItem(label: c.name ?? c.code!, value: c.code!),
                  ];
                },
              ),
            ],
          ),
        ],
      ),
      _Section(
        title: l10n.contentsSectionVisuals,
        icon: LucideIcons.image,
        children: [
          _Row(
            children: [
              ImagePickerField(
                label: l10n.contentsPoster,
                height: 260,
                initialImageUrl: content?.posterUrl,
                onImageSelected: (bytes, name) => poster.value = toUpload(bytes, name),
              ),
              ImagePickerField(
                label: l10n.contentsBanner,
                height: 260,
                initialImageUrl: content?.bannerUrl,
                onImageSelected: (bytes, name) => banner.value = toUpload(bytes, name),
              ),
            ],
          ),
        ],
      ),
    ];

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final f in fields) ...[f, Spacers.lg],
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 12,
            runSpacing: 12,
            children: [
              AppButton.secondary(label: l10n.commonCancel, onPressed: isSaving.value ? null : onCancel),
              AppButton(
                label: content == null ? l10n.commonCreate : l10n.commonSave,
                icon: LucideIcons.check,
                isLoading: isSaving.value,
                onPressed: submit,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.icon, required this.children, this.trailing});

  final String title;
  final IconData icon;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => AppCard(
    title: title,
    icon: icon,
    trailing: trailing,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[if (i > 0) Spacers.md, children[i]],
      ],
    ),
  );
}

/// Champs côte à côte sur grand écran, empilés sur mobile.
class _Row extends StatelessWidget {
  const _Row({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (context.isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) Spacers.md, children[i]],
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < children.length; i++) ...[if (i > 0) Spacers.md, Expanded(child: children[i])],
      ],
    );
  }
}

class _Select<T> extends StatelessWidget {
  const _Select({required this.label, required this.value, required this.options, required this.onChanged});

  final String label;
  final T? value;
  final Map<T, String> options;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<T>(
    initialValue: options.containsKey(value) ? value : null,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    borderRadius: BorderRadius.circular(12),
    items: [
      for (final e in options.entries)
        DropdownMenuItem(
          value: e.key,
          child: Text(e.value, overflow: TextOverflow.ellipsis),
        ),
    ],
    onChanged: onChanged,
    validator: (v) => v == null ? context.l10n.commonRequiredField : null,
  );
}

/// Lit un provider `autoDispose` ponctuellement en le gardant en vie le temps
/// de la requête (un simple `ref.read(...future)` peut le libérer en cours de route).
Future<T> _fetch<T>(WidgetRef ref, ProviderListenable<Future<T>> provider) async {
  final subscription = ref.listenManual(provider, (_, _) {});
  try {
    return await subscription.read();
  } finally {
    subscription.close();
  }
}
