import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/app/theme/theme.dart';
import 'package:ivistream_dashboard_admin/src/features/users/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/users/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Fiche détaillée d'un utilisateur (profil, essai, abonnement, profils).
class UserDetailsDialog extends ConsumerWidget {
  const UserDetailsDialog({super.key, required this.userId});

  final String userId;

  static Future<void> show(BuildContext context, String userId) => showDialog<void>(
    context: context,
    builder: (_) => UserDetailsDialog(userId: userId),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final details = ref.watch(userDetailsProvider(userId));

    return FormDialog(
      title: details.value?.displayName ?? l10n.commonDetails,
      subtitle: details.value?.email,
      icon: LucideIcons.user,
      maxWidth: 600,
      actions: [AppButton.secondary(label: l10n.commonClose, onPressed: () => Navigator.of(context).pop())],
      child: switch (details) {
        AsyncValue(:final value?) => _Body(user: value),
        AsyncValue(:final error?) => ErrorView(
          error: error,
          compact: true,
          onRetry: () => ref.invalidate(userDetailsProvider(userId)),
        ),
        _ => const LoadingView(),
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.user});

  final AdminUserModel user;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final subscription = user.subscription;
    final profiles = user.profiles ?? const <UserProfileModel>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            AppAvatar(name: user.displayName, size: 56),
            const SizedBox(width: 16),
            Expanded(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StatusBadge(
                    user.isActive ? l10n.commonActive : l10n.commonInactive,
                    tone: user.isActive ? StatusTone.success : StatusTone.danger,
                  ),
                  StatusBadge(l10n.trialStatus(user.trialStatus), tone: DomainTones.trialStatus(user.trialStatus)),
                  if (user.emailVerified)
                    StatusBadge(l10n.usersEmailVerified, tone: StatusTone.info, icon: LucideIcons.badgeCheck),
                ],
              ),
            ),
          ],
        ),
        Spacers.lg,
        InfoRow(l10n.usersId, user.id),
        InfoRow(l10n.commonPhone, user.phone.or(l10n.commonNotAvailable)),
        InfoRow(l10n.commonCountry, user.countryCode.or(l10n.commonNotAvailable)),
        InfoRow(l10n.usersEmailVerified, user.emailVerified ? l10n.commonYes : l10n.commonNo),
        if (user.trialEndsAt != null) InfoRow(l10n.usersTrialEnd, user.trialEndsAt.toDateTime()),
        InfoRow(l10n.usersSignedUpAt, user.createdAt.toDateTime(l10n.commonNotAvailable)),
        if (user.lastSignInAt != null) InfoRow(l10n.usersLastSignIn, user.lastSignInAt.toDateTime()),
        InfoRow(l10n.usersPayments, AmountUtil.format(user.paymentsCount ?? 0)),
        Spacers.lg,
        Text(l10n.usersSubscription, style: context.textTheme.titleSmall),
        Spacers.sm,
        if (subscription == null)
          Text(l10n.usersNoSubscription, style: context.textTheme.bodySmall)
        else
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: .06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.success.withValues(alpha: .25)),
            ),
            child: Row(
              children: [
                const Icon(LucideIcons.creditCard, size: 20, color: AppColors.success),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(subscription.planName.or(l10n.commonUnknown), style: context.textTheme.labelLarge),
                      if (subscription.expiresAt != null)
                        Text(
                          l10n.usersSubscriptionExpires(subscription.expiresAt.toShortDate()),
                          style: context.textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                StatusBadge(subscription.status, tone: StatusTone.success),
              ],
            ),
          ),
        if (profiles.isNotEmpty) ...[
          Spacers.lg,
          Text(l10n.usersProfiles(profiles.length), style: context.textTheme.titleSmall),
          Spacers.sm,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final profile in profiles)
                Chip(
                  avatar: Icon(profile.isChild ? LucideIcons.baby : LucideIcons.user, size: 16),
                  label: Text(
                    [
                      profile.name,
                      if (profile.isPrimary) l10n.usersProfilePrimary,
                      if (profile.isChild) l10n.usersProfileChild,
                    ].join(' · '),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
