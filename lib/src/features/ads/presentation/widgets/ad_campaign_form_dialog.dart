import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_dropdown/multi_dropdown.dart';

import 'package:ivistream_dashboard_admin/src/features/ads/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/ads/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/country/country.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Création ([campaign] nul) ou modification d'une campagne.
class AdCampaignFormDialog extends HookConsumerWidget {
  const AdCampaignFormDialog({super.key, this.campaign});

  final AdCampaignModel? campaign;

  /// Renvoie `true` si l'enregistrement a réussi.
  static Future<bool> show(BuildContext context, {AdCampaignModel? campaign}) async =>
      await showDialog<bool>(
        context: context,
        builder: (_) => AdCampaignFormDialog(campaign: campaign),
      ) ??
      false;

  static num? _amount(String value) => num.tryParse(value.replaceAll(',', '.').trim());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = campaign;
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final advertiser = useTextEditingController(text: c?.advertiserName);
    final title = useTextEditingController(text: c?.title);
    final videoUrl = useTextEditingController(text: c?.videoUrl);
    final duration = useTextEditingController(text: c == null ? '' : '${c.durationSeconds}');
    final skip = useTextEditingController(text: '${c?.skippableAfterSeconds ?? ''}');
    final clickUrl = useTextEditingController(text: c?.clickUrl);
    final cpm = useTextEditingController(text: '${c?.cpmAmount ?? ''}');
    final weight = useTextEditingController(text: '${c?.weight ?? 1}');
    final countries = useState<List<String>>(c?.targetCountries ?? const []);
    final startsAt = useState<DateTime?>(c?.startsAt.toDateOrNull);
    final endsAt = useState<DateTime?>(c?.endsAt.toDateOrNull);
    final isActive = useState(c?.isActive ?? true);
    final periodError = useState<String?>(null);
    final state = ref.watch(adsControllerProvider);

    // L'API n'accepte que http(s).
    String? httpUrl(String? value) =>
        value.isNullOrBlank || RegExp(r'^https?://[^\s/]+\S*$', caseSensitive: false).hasMatch(value!.trim())
        ? null
        : l10n.personsInvalidUrl;

    Future<void> submit() async {
      final valid = formKey.currentState?.validate() ?? false;
      final (start, end) = (startsAt.value, endsAt.value);
      periodError.value = start != null && end != null && !end.isAfter(start) ? l10n.featuredInvalidPeriod : null;
      if (!valid || periodError.value != null) return;
      final link = clickUrl.text.trim();
      final body = AdCampaignRequestModel(
        advertiserName: advertiser.text.trim(),
        title: title.text.trim(),
        videoUrl: videoUrl.text.trim(),
        durationSeconds: int.parse(duration.text.trim()),
        isActive: isActive.value,
        targetCountries: countries.value,
        cpmAmount: _amount(cpm.text),
        startsAt: start,
        endsAt: end,
        skippableAfterSeconds: int.tryParse(skip.text.trim()),
        clickUrl: link.isEmpty ? null : link,
        weight: int.parse(weight.text.trim()),
      );
      final notifier = ref.read(adsControllerProvider.notifier);
      final ok = c == null ? await notifier.create(body) : await notifier.updateCampaign(c.id, body);
      if (ok && context.mounted) Navigator.of(context).pop(true);
    }

    return FormDialog(
      title: c == null ? l10n.adsNew : l10n.adsEdit,
      subtitle: l10n.adsSubtitle,
      icon: LucideIcons.megaphone,
      maxWidth: 560,
      actions: [
        AppButton.secondary(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop(false)),
        AppButton(
          label: c == null ? l10n.commonAdd : l10n.commonSave,
          icon: LucideIcons.check,
          isLoading: state.isLoading,
          onPressed: submit,
        ),
      ],
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.hasError) ...[ErrorView(error: state.error!, compact: true), Spacers.md],
            AppTextField(
              controller: advertiser,
              label: l10n.adsAdvertiser,
              validator: Validators.required(l10n.commonRequiredField),
            ),
            Spacers.md,
            AppTextField(
              controller: title,
              label: l10n.adsTitle,
              validator: Validators.required(l10n.commonRequiredField),
            ),
            Spacers.md,
            AppTextField(
              controller: videoUrl,
              label: l10n.adsVideoUrl,
              helperText: l10n.adsVideoUrlHint,
              keyboardType: TextInputType.url,
              validator: Validators.all([Validators.required(l10n.commonRequiredField), httpUrl]),
            ),
            Spacers.md,
            AppTextField(
              controller: duration,
              label: l10n.adsDuration,
              helperText: l10n.adsDurationHint,
              keyboardType: TextInputType.number,
              validator: Validators.integer(l10n.commonInvalidNumber, optional: false, min: 1, max: 300),
            ),
            Spacers.md,
            AppTextField(
              controller: skip,
              label: l10n.adsSkippableAfter,
              helperText: l10n.adsSkippableAfterHint,
              keyboardType: TextInputType.number,
              // Strictement inférieur à la durée de la vidéo.
              validator: (v) => Validators.integer(
                l10n.adsSkippableInvalid,
                min: 0,
                max: (int.tryParse(duration.text.trim()) ?? 301) - 1,
              )(v),
            ),
            Spacers.md,
            AppTextField(
              controller: clickUrl,
              label: l10n.adsClickUrl,
              keyboardType: TextInputType.url,
              validator: httpUrl,
            ),
            Spacers.md,
            SearchDropdownField(
              label: l10n.adsTargetCountries,
              isRequired: false,
              preSelectedItems: [
                for (final code in c?.targetCountries ?? const <String>[]) DropdownItem(label: code, value: code),
              ],
              onSelectionChange: (codes) => countries.value = codes,
              onSearch: (q) async => [
                for (final country in await ref.read(countrySearchProvider(q).future))
                  if (country.code != null) DropdownItem(label: country.name ?? country.code!, value: country.code!),
              ],
            ),
            Spacers.xs,
            Text(l10n.adsTargetCountriesHint, style: context.textTheme.bodySmall),
            Spacers.md,
            DateTimeField(
              label: l10n.featuredStartsAt,
              helperText: l10n.featuredStartsAtHint,
              value: startsAt.value,
              onChanged: (v) => startsAt.value = v,
            ),
            Spacers.md,
            DateTimeField(
              label: l10n.featuredEndsAt,
              helperText: l10n.featuredEndsAtHint,
              errorText: periodError.value,
              value: endsAt.value,
              onChanged: (v) => endsAt.value = v,
            ),
            Spacers.md,
            AppTextField(
              controller: cpm,
              label: '${l10n.adsCpm} (${c?.currency ?? 'XOF'})',
              helperText: l10n.adsCpmHint,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) => v.isNullOrBlank || (_amount(v!) ?? -1) >= 0 ? null : l10n.commonInvalidNumber,
            ),
            Spacers.md,
            AppTextField(
              controller: weight,
              label: l10n.adsWeight,
              helperText: l10n.adsWeightHint,
              keyboardType: TextInputType.number,
              validator: Validators.integer(l10n.commonInvalidNumber, optional: false, min: 1, max: 100),
            ),
            Spacers.sm,
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.commonActive),
              value: isActive.value,
              onChanged: (v) => isActive.value = v,
            ),
          ],
        ),
      ),
    );
  }
}
