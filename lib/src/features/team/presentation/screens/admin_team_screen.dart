import 'package:auto_route/auto_route.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/features/auth/auth.dart';
import 'package:ivistream_dashboard_admin/src/features/team/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/team/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/team/presentation/widgets/widgets.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

@RoutePage()
class AdminTeamScreen extends ConsumerWidget {
  const AdminTeamScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final invitationsCount = ref.watch(teamInvitationsProvider).value?.length;

    ref.listen(teamControllerProvider, (_, next) {
      if (next.hasError) context.showError(next.error!.toLocalizedMessage(context));
    });

    return DefaultTabController(
      length: 2,
      child: Builder(
        builder: (context) {
          final tabs = DefaultTabController.of(context);
          return ListenableBuilder(
            listenable: tabs,
            builder: (context, _) => PageBody(
              onRefresh: () async {
                ref
                  ..invalidate(teamMembersProvider)
                  ..invalidate(teamInvitationsProvider);
                await ref.read(teamMembersProvider.future);
              },
              children: [
                PageHeader(
                  title: l10n.teamTitle,
                  subtitle: l10n.teamSubtitle,
                  actions: [
                    AppButton(
                      label: l10n.teamInvite,
                      icon: LucideIcons.userPlus,
                      onPressed: () => showDialog<bool>(context: context, builder: (_) => const InviteMemberDialog()),
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TabBar(
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    tabs: [
                      Tab(icon: const Icon(LucideIcons.users, size: 18), text: l10n.teamTabMembers),
                      Tab(
                        icon: const Icon(LucideIcons.mail, size: 18),
                        text: invitationsCount == null || invitationsCount == 0
                            ? l10n.teamTabInvitations
                            : '${l10n.teamTabInvitations} ($invitationsCount)',
                      ),
                    ],
                  ),
                ),
                if (tabs.index == 0) const _MembersTab() else const _InvitationsTab(),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MembersTab extends ConsumerWidget {
  const _MembersTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final query = ref.watch(teamQueryProvider);
    final members = ref.watch(teamMembersProvider);
    final page = members.value;
    final currentAdminId = ref.watch(currentAdminProvider.select((a) => a?.id));

    final toolbar = SearchField(
      initialValue: query.search,
      hint: l10n.teamSearchHint,
      onChanged: ref.read(teamQueryProvider.notifier).search,
    );

    if (page == null) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            toolbar,
            const SizedBox(height: 16),
            if (members.error case final error?)
              ErrorView(error: error, compact: true, onRetry: () => ref.invalidate(teamMembersProvider))
            else
              const LoadingView(),
          ],
        ),
      );
    }

    return AppTable<AdminMemberModel>(
      toolbar: toolbar,
      items: page.items,
      pagination: page.pagination,
      onPageChanged: ref.read(teamQueryProvider.notifier).goToPage,
      isRefreshing: members.isLoading,
      emptyMessage: query.search == null ? l10n.teamNoMembers : l10n.commonNoResults,
      actionWidth: 60,
      // On ne s'auto-modifie pas (rôle / désactivation de son propre compte).
      actionBuilder: (m) => m.userId == currentAdminId ? const SizedBox.shrink() : _MemberMenu(member: m),
      columns: [
        TableColumnDef(
          label: l10n.teamColMember,
          flex: 3,
          cell: (m) => Row(
            children: [
              AppAvatar(name: m.fullName.or(m.email)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m.fullName.or(m.email),
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(m.email, overflow: TextOverflow.ellipsis, style: context.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
        TableColumnDef(
          label: l10n.commonRole,
          flex: 2,
          cell: (m) => StatusBadge(m.role.label(l10n), tone: m.role.tone, dot: false),
        ),
        TableColumnDef(
          label: l10n.teamColLastLogin,
          flex: 2,
          cell: (m) => Text(m.lastLoginAt?.dateTime ?? l10n.teamNever, style: context.textTheme.bodySmall),
        ),
        TableColumnDef(
          label: l10n.commonStatus,
          cell: (m) => StatusBadge(
            m.isActive ? l10n.commonActive : l10n.commonInactive,
            tone: m.isActive ? StatusTone.success : StatusTone.neutral,
          ),
        ),
      ],
    );
  }
}

enum _MemberAction { role, toggle, remove }

class _MemberMenu extends ConsumerWidget {
  const _MemberMenu({required this.member});

  final AdminMemberModel member;

  Future<void> _handle(BuildContext context, WidgetRef ref, _MemberAction action) async {
    final l10n = context.l10n;
    final controller = ref.read(teamControllerProvider.notifier);
    final name = member.fullName.or(member.email);

    switch (action) {
      case _MemberAction.role:
        final role = await showDialog<AdminRole>(
          context: context,
          builder: (_) => RolePickerDialog(current: member.role),
        );
        if (role == null || role == member.role) return;
        await controller.changeRole(member.id, role);
        if (context.mounted && !ref.read(teamControllerProvider).hasError) {
          context.showSuccess(l10n.teamRoleUpdated);
        }
      case _MemberAction.toggle:
        if (member.isActive) {
          final ok = await showConfirmDialog(
            context,
            title: l10n.teamDeactivateTitle,
            message: l10n.teamDeactivateMessage(name),
            confirmLabel: l10n.teamDeactivate,
            destructive: true,
          );
          if (!ok) return;
        }
        await controller.setActive(member.id, isActive: !member.isActive);
        if (context.mounted && !ref.read(teamControllerProvider).hasError) {
          context.showSuccess(l10n.teamMemberUpdated);
        }
      case _MemberAction.remove:
        final ok = await showConfirmDialog(
          context,
          title: l10n.teamRemoveTitle,
          message: l10n.teamRemoveMessage(name),
          confirmLabel: l10n.teamRemove,
          icon: LucideIcons.userMinus,
          destructive: true,
        );
        if (!ok) return;
        await controller.remove(member.id);
        if (context.mounted && !ref.read(teamControllerProvider).hasError) {
          context.showSuccess(l10n.teamMemberRemoved);
        }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final danger = context.colors.error;
    return PopupMenuButton<_MemberAction>(
      tooltip: l10n.commonActions,
      icon: const Icon(LucideIcons.ellipsisVertical, size: 18),
      onSelected: (a) => _handle(context, ref, a),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: _MemberAction.role,
          child: _MenuRow(icon: LucideIcons.shield, label: l10n.teamChangeRole),
        ),
        PopupMenuItem(
          value: _MemberAction.toggle,
          child: _MenuRow(
            icon: member.isActive ? LucideIcons.userX : LucideIcons.userCheck,
            label: member.isActive ? l10n.teamDeactivate : l10n.teamReactivate,
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: _MemberAction.remove,
          child: _MenuRow(icon: LucideIcons.trash2, label: l10n.teamRemove, color: danger),
        ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 18, color: color),
      const SizedBox(width: 12),
      Text(label, style: TextStyle(color: color)),
    ],
  );
}

class _InvitationsTab extends ConsumerWidget {
  const _InvitationsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return switch (ref.watch(teamInvitationsProvider)) {
      AsyncValue(:final value?) when value.isEmpty => AppCard(
        child: EmptyView(message: l10n.teamNoInvitations, icon: LucideIcons.mailOpen),
      ),
      AsyncValue(:final value?) => AppCard(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            for (var i = 0; i < value.length; i++) ...[
              if (i > 0) const Divider(),
              _InvitationTile(invitation: value[i]),
            ],
          ],
        ),
      ),
      AsyncValue(:final error?) => ErrorView(
        error: error,
        compact: true,
        onRetry: () => ref.invalidate(teamInvitationsProvider),
      ),
      _ => const LoadingView(),
    };
  }
}

class _InvitationTile extends ConsumerWidget {
  const _InvitationTile({required this.invitation});

  final AdminInvitationModel invitation;

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await showConfirmDialog(
      context,
      title: l10n.teamCancelInvitationTitle,
      message: l10n.teamCancelInvitationMessage(invitation.email),
      confirmLabel: l10n.teamCancelInvitation,
      cancelLabel: l10n.commonNo,
      destructive: true,
    );
    if (!ok) return;
    await ref.read(teamControllerProvider.notifier).cancelInvitation(invitation.id);
    if (context.mounted && !ref.read(teamControllerProvider).hasError) {
      context.showSuccess(l10n.teamInvitationCancelled);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final expires = invitation.expiresAt;
    final details = [
      if (invitation.invitedByName != null) l10n.teamInvitedBy(invitation.invitedByName!),
      if (invitation.createdAt != null) invitation.createdAt!.shortDate,
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          AppAvatar(name: invitation.email, color: invitation.role.tone.color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  invitation.email,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                if (details.isNotEmpty) Text(details, style: context.textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusBadge(invitation.role.label(l10n), tone: invitation.role.tone, dot: false),
              if (invitation.isExpired)
                StatusBadge(l10n.teamInvitationExpired, tone: StatusTone.danger)
              else if (expires != null)
                StatusBadge(l10n.teamInvitationExpires(expires.shortDate), tone: StatusTone.warning),
            ],
          ),
          IconButton(
            tooltip: l10n.teamCancelInvitation,
            onPressed: () => _cancel(context, ref),
            icon: Icon(LucideIcons.x, size: 18, color: context.colors.error),
          ),
        ],
      ),
    );
  }
}
