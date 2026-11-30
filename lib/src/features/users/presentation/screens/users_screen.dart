import 'package:auto_route/auto_route.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/users/application/application.dart';
import 'package:ivistream_dashboard_admin/src/features/users/data/data.dart';
import 'package:ivistream_dashboard_admin/src/features/users/presentation/widgets/widgets.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

@RoutePage()
class UsersScreen extends HookConsumerWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final users = ref.watch(usersProvider);
    final filter = ref.watch(usersFilterProvider);
    final filterNotifier = ref.read(usersFilterProvider.notifier);
    // Change de clé à chaque réinitialisation → le champ de recherche se vide.
    final searchResetKey = useState(0);

    // Garde le contrôleur en vie et affiche ses erreurs.
    ref.listen(usersControllerProvider, (_, next) {
      if (next.hasError && !next.isLoading) context.showError(next.error!.toLocalizedMessage(context));
    });

    Future<void> toggleStatus(AdminUserModel user) async {
      final activate = !user.isActive;
      final confirmed = await showConfirmDialog(
        context,
        title: activate ? l10n.usersActivateTitle(user.displayName) : l10n.usersDeactivateTitle(user.displayName),
        message: activate ? l10n.usersActivateMessage : l10n.usersDeactivateMessage,
        confirmLabel: activate ? l10n.usersActionActivate : l10n.usersActionDeactivate,
        icon: activate ? LucideIcons.userCheck : LucideIcons.userX,
        destructive: !activate,
      );
      if (!confirmed) return;
      await ref.read(usersControllerProvider.notifier).setActive(user.id, isActive: activate);
      if (context.mounted && !ref.read(usersControllerProvider).hasError) {
        context.showSuccess(activate ? l10n.usersActivated : l10n.usersDeactivated);
      }
    }

    void onAction(AdminUserModel user, _UserAction action) => switch (action) {
      _UserAction.details => UserDetailsDialog.show(context, user.id),
      _UserAction.toggleStatus => toggleStatus(user),
      _UserAction.extendTrial => ExtendTrialDialog.show(context, user),
    };

    final toolbar = Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SearchField(
          key: ValueKey(searchResetKey.value),
          initialValue: filter.search,
          hint: l10n.usersSearchHint,
          width: context.isMobile ? double.infinity : 320,
          onChanged: filterNotifier.search,
        ),
        FilterMenu(
          label: l10n.usersFilterStatus,
          value: filter.status,
          options: {'active': l10n.commonActive, 'inactive': l10n.commonInactive},
          onChanged: filterNotifier.setStatus,
        ),
        FilterMenu(
          label: l10n.usersFilterTrial,
          value: filter.trialStatus,
          options: {
            for (final s in const ['available', 'active', 'expired', 'converted']) s: l10n.trialStatus(s),
          },
          onChanged: filterNotifier.setTrialStatus,
        ),
        if (filter.hasFilters)
          AppButton.ghost(
            label: l10n.commonClearFilters,
            icon: LucideIcons.x,
            compact: true,
            onPressed: () {
              filterNotifier.reset();
              searchResetKey.value++;
            },
          ),
      ],
    );

    final page = users.value;
    return PageBody(
      onRefresh: () async {
        ref.invalidate(usersProvider);
        await ref.read(usersProvider.future);
      },
      children: [
        PageHeader(
          title: l10n.usersTitle,
          subtitle: page == null ? l10n.usersSubtitle : l10n.commonTotalItems(page.pagination.total),
        ),
        if (users.hasError && page == null)
          AppCard(
            child: Column(
              children: [
                toolbar,
                ErrorView(error: users.error!, onRetry: () => ref.invalidate(usersProvider)),
              ],
            ),
          )
        else if (page == null)
          AppCard(child: Column(children: [toolbar, const LoadingView()]))
        else if (context.isMobile)
          _UsersCards(
            page: page,
            toolbar: toolbar,
            isRefreshing: users.isLoading,
            onAction: onAction,
            onPageChanged: filterNotifier.goToPage,
          )
        else
          AppTable<AdminUserModel>(
            toolbar: toolbar,
            items: page.items,
            pagination: page.pagination,
            onPageChanged: filterNotifier.goToPage,
            isRefreshing: users.isLoading,
            emptyMessage: l10n.usersEmpty,
            onRowTap: (user) => onAction(user, _UserAction.details),
            actionWidth: 110,
            columns: [
              TableColumnDef(
                label: l10n.usersColumnUser,
                flex: 3,
                cell: (u) => _UserIdentity(user: u),
              ),
              TableColumnDef(
                label: l10n.commonStatus,
                flex: 2,
                cell: (u) => StatusBadge(
                  u.isActive ? l10n.commonActive : l10n.commonInactive,
                  tone: u.isActive ? StatusTone.success : StatusTone.danger,
                ),
              ),
              TableColumnDef(
                label: l10n.usersColumnTrial,
                flex: 2,
                cell: (u) => StatusBadge(l10n.trialStatus(u.trialStatus), tone: DomainTones.trialStatus(u.trialStatus)),
              ),
              TableColumnDef(
                label: l10n.usersColumnSignedUp,
                flex: 2,
                cell: (u) => Text(u.createdAt.toShortDate(), style: context.textTheme.bodySmall),
              ),
            ],
            actionBuilder: (u) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: u.isActive ? l10n.usersActionDeactivate : l10n.usersActionActivate,
                  onPressed: () => onAction(u, _UserAction.toggleStatus),
                  icon: Icon(
                    u.isActive ? LucideIcons.userX : LucideIcons.userCheck,
                    size: 18,
                    color: u.isActive ? StatusTone.danger.color : StatusTone.success.color,
                  ),
                ),
                IconButton(
                  tooltip: l10n.usersActionExtendTrial,
                  onPressed: () => onAction(u, _UserAction.extendTrial),
                  icon: Icon(LucideIcons.clockPlus, size: 18, color: context.colors.primary),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

enum _UserAction { details, toggleStatus, extendTrial }

class _UserIdentity extends StatelessWidget {
  const _UserIdentity({required this.user});

  final AdminUserModel user;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      AppAvatar(name: user.displayName),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              user.fullName.or(context.l10n.usersNoName),
              style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
            Text(user.email, style: context.textTheme.bodySmall, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    ],
  );
}

/// Liste en cartes pour les petits écrans.
class _UsersCards extends StatelessWidget {
  const _UsersCards({
    required this.page,
    required this.toolbar,
    required this.isRefreshing,
    required this.onAction,
    required this.onPageChanged,
  });

  final Paginated<AdminUserModel> page;
  final Widget toolbar;
  final bool isRefreshing;
  final void Function(AdminUserModel, _UserAction) onAction;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(child: toolbar),
        SizedBox(height: 2, child: isRefreshing ? const LinearProgressIndicator(minHeight: 2) : null),
        Spacers.sm,
        if (page.items.isEmpty)
          AppCard(
            child: EmptyView(message: l10n.usersEmpty, icon: LucideIcons.userX),
          )
        else
          for (final user in page.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                padding: const EdgeInsets.all(16),
                onTap: () => onAction(user, _UserAction.details),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: _UserIdentity(user: user)),
                        PopupMenuButton<_UserAction>(
                          onSelected: (action) => onAction(user, action),
                          itemBuilder: (_) => [
                            PopupMenuItem(value: _UserAction.details, child: Text(l10n.usersActionDetails)),
                            PopupMenuItem(
                              value: _UserAction.toggleStatus,
                              child: Text(user.isActive ? l10n.usersActionDeactivate : l10n.usersActionActivate),
                            ),
                            PopupMenuItem(value: _UserAction.extendTrial, child: Text(l10n.usersActionExtendTrial)),
                          ],
                        ),
                      ],
                    ),
                    Spacers.sm,
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        StatusBadge(
                          user.isActive ? l10n.commonActive : l10n.commonInactive,
                          tone: user.isActive ? StatusTone.success : StatusTone.danger,
                        ),
                        StatusBadge(
                          l10n.trialStatus(user.trialStatus),
                          tone: DomainTones.trialStatus(user.trialStatus),
                        ),
                      ],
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
}
