import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter/foundation.dart' show immutable;

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/users/application/users_controller.dart';
import 'package:ivistream_dashboard_admin/src/features/users/data/data.dart';
import 'package:hooks_riverpod/misc.dart' show FutureProviderFamily;

final usersApiProvider = Provider<UsersApi>((ref) => UsersApi(ref.watch(dioProvider)));

final usersRepositoryProvider = Provider<UsersRepository>((ref) => UsersRepository(ref.watch(usersApiProvider)));

/// Filtres de la liste des abonnés.
@immutable
class UsersFilter {
  const UsersFilter({this.page = 1, this.search, this.status, this.trialStatus});

  final int page;
  final String? search;

  /// active | inactive
  final String? status;

  /// available | active | expired | converted
  final String? trialStatus;

  bool get hasFilters => search != null || status != null || trialStatus != null;

  @override
  bool operator ==(Object other) =>
      other is UsersFilter &&
      other.page == page &&
      other.search == search &&
      other.status == status &&
      other.trialStatus == trialStatus;

  @override
  int get hashCode => Object.hash(page, search, status, trialStatus);
}

class UsersFilterNotifier extends Notifier<UsersFilter> {
  @override
  UsersFilter build() => const UsersFilter();

  void search(String? value) => state = UsersFilter(
    search: (value?.trim().isEmpty ?? true) ? null : value!.trim(),
    status: state.status,
    trialStatus: state.trialStatus,
  );

  void setStatus(String? status) =>
      state = UsersFilter(search: state.search, status: status, trialStatus: state.trialStatus);

  void setTrialStatus(String? trialStatus) =>
      state = UsersFilter(search: state.search, status: state.status, trialStatus: trialStatus);

  void goToPage(int page) =>
      state = UsersFilter(page: page, search: state.search, status: state.status, trialStatus: state.trialStatus);

  void reset() => state = const UsersFilter();
}

final usersFilterProvider = NotifierProvider<UsersFilterNotifier, UsersFilter>(UsersFilterNotifier.new);

final FutureProvider<Paginated<AdminUserModel>> usersProvider = FutureProvider.autoDispose<Paginated<AdminUserModel>>((
  ref,
) async {
  final f = ref.watch(usersFilterProvider);
  final result = await ref
      .watch(usersRepositoryProvider)
      .getAll(page: f.page, search: f.search, status: f.status, trialStatus: f.trialStatus);
  return result.getOrThrow();
});

final FutureProviderFamily<AdminUserModel, String> userDetailsProvider = FutureProvider.autoDispose
    .family<AdminUserModel, String>(
      (ref, id) async => (await ref.watch(usersRepositoryProvider).getById(id)).getOrThrow(),
    );

final AsyncNotifierProvider<UsersController, void> usersControllerProvider =
    AsyncNotifierProvider.autoDispose<UsersController, void>(UsersController.new);
