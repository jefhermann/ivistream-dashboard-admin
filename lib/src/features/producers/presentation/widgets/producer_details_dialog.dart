import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/producers/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/presentation/widgets/add_member_dialog.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/presentation/widgets/producer_labels.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/presentation/widgets/producer_logo.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Fiche producteur : informations et gestion de l'équipe.
class ProducerDetailsDialog extends ConsumerWidget {
  const ProducerDetailsDialog({super.key, required this.producerId});

  final String producerId;

  static Future<void> show(BuildContext context, String producerId) => showDialog<void>(
    context: context,
    builder: (_) => ProducerDetailsDialog(producerId: producerId),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final details = ref.watch(producerDetailsProvider(producerId));

    return FormDialog(
      title: details.value?.name ?? l10n.commonDetails,
      subtitle: details.value?.description,
      icon: LucideIcons.building2,
      maxWidth: 640,
      actions: [AppButton.secondary(label: l10n.commonClose, onPressed: () => Navigator.of(context).pop())],
      child: switch (details) {
        AsyncValue(:final value?) => _Body(producer: value),
        AsyncValue(:final error?) => ErrorView(
          error: error,
          compact: true,
          onRetry: () => ref.invalidate(producerDetailsProvider(producerId)),
        ),
        _ => const LoadingView(),
      },
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.producer});

  final AdminProducerModel producer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final members = producer.members ?? const <ProducerMemberModel>[];

    Future<void> remove(ProducerMemberModel member) async {
      final name = member.userName.or(member.userEmail);
      final confirmed = await showConfirmDialog(
        context,
        title: l10n.producersRemoveMemberTitle,
        message: l10n.producersRemoveMemberMessage(name),
        confirmLabel: l10n.producersRemoveMember,
        icon: LucideIcons.userMinus,
        destructive: true,
      );
      if (!confirmed) return;
      await ref.read(producersControllerProvider.notifier).removeMember(producer.id, member.id);
      if (context.mounted && !ref.read(producersControllerProvider).hasError) {
        context.showSuccess(l10n.producersMemberRemoved);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ProducerLogo(producer: producer, size: 56),
            const SizedBox(width: 16),
            Expanded(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StatusBadge(
                    producer.isVerified ? l10n.producersVerified : l10n.producersNotVerified,
                    tone: producer.isVerified ? StatusTone.success : StatusTone.neutral,
                    icon: producer.isVerified ? LucideIcons.badgeCheck : null,
                  ),
                  StatusBadge(
                    '${l10n.producersContents} : ${AmountUtil.format(producer.contentsCount ?? 0)}',
                    tone: StatusTone.info,
                    icon: LucideIcons.clapperboard,
                  ),
                ],
              ),
            ),
          ],
        ),
        Spacers.lg,
        InfoRow(l10n.producersSlug, producer.slug.or(l10n.commonNotAvailable)),
        InfoRow(l10n.commonCountry, producer.countryCode.or(l10n.commonNotAvailable)),
        InfoRow(l10n.producersContact, producer.contact.or(l10n.commonNotAvailable)),
        InfoRow(l10n.commonEmail, producer.email.or(l10n.commonNotAvailable)),
        InfoRow(l10n.commonCreatedAt, producer.createdAt.toShortDate(l10n.commonNotAvailable)),
        Spacers.lg,
        Row(
          children: [
            Expanded(child: Text(l10n.producersTeam(members.length), style: context.textTheme.titleSmall)),
            AppButton.ghost(
              label: l10n.producersAddMember,
              icon: LucideIcons.userPlus,
              compact: true,
              onPressed: () => AddMemberDialog.show(context, producer.id),
            ),
          ],
        ),
        Spacers.sm,
        if (members.isEmpty)
          EmptyView(message: l10n.producersNoMembers, icon: LucideIcons.users, compact: true)
        else
          for (final member in members)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.colors.outline),
              ),
              child: Row(
                children: [
                  AppAvatar(name: member.userName.or(member.userEmail)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          member.userName.or(l10n.commonUnknown),
                          style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(member.userEmail, style: context.textTheme.bodySmall, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  StatusBadge(
                    member.role.label(l10n),
                    tone: member.role == ProducerMemberRole.owner ? StatusTone.violet : StatusTone.primary,
                  ),
                  IconButton(
                    tooltip: l10n.producersRemoveMember,
                    onPressed: () => remove(member),
                    icon: Icon(LucideIcons.userMinus, size: 18, color: context.colors.error),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}
