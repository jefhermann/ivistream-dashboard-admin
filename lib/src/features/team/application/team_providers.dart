import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/team/application/team_controller.dart';
import 'package:ivistream_dashboard_admin/src/features/team/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

final teamApiProvider = Provider<TeamApi>((ref) => TeamApi(ref.watch(dioProvider)));

final teamRepositoryProvider = Provider<TeamRepository>((ref) => TeamRepository(ref.watch(teamApiProvider)));

class TeamQueryNotifier extends Notifier<PageQuery> {
  @override
  PageQuery build() => const PageQuery();

  void search(String? value) => state = state.withSearch(value);
  void goToPage(int page) => state = state.withPage(page);
}

final teamQueryProvider = NotifierProvider<TeamQueryNotifier, PageQuery>(TeamQueryNotifier.new);

final FutureProvider<Paginated<AdminMemberModel>> teamMembersProvider =
    FutureProvider.autoDispose<Paginated<AdminMemberModel>>((ref) async {
      final query = ref.watch(teamQueryProvider);
      final result = await ref
          .watch(teamRepositoryProvider)
          .getMembers(search: query.search, page: query.page, limit: query.limit);
      return result.getOrThrow();
    });

final FutureProvider<List<AdminInvitationModel>> teamInvitationsProvider =
    FutureProvider.autoDispose<List<AdminInvitationModel>>(
      (ref) async => (await ref.watch(teamRepositoryProvider).getInvitations()).getOrThrow(),
    );

final AsyncNotifierProvider<TeamController, void> teamControllerProvider =
    AsyncNotifierProvider.autoDispose<TeamController, void>(TeamController.new);
