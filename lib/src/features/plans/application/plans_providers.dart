import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/auth/auth.dart';
import 'package:ivistream_dashboard_admin/src/features/plans/application/plans_controller.dart';
import 'package:ivistream_dashboard_admin/src/features/plans/data/data.dart';

final plansApiProvider = Provider<PlansApi>((ref) => PlansApi(ref.watch(dioProvider)));

final plansRepositoryProvider = Provider<PlansRepository>((ref) => PlansRepository(ref.watch(plansApiProvider)));

/// Rôles autorisés par l'API à modifier les plans (analyste et support consultent).
final canManagePlansProvider = Provider<bool>(
  (ref) => switch (ref.watch(currentAdminProvider)?.role) {
    AdminRole.superAdmin || AdminRole.financeManager => true,
    _ => false,
  },
);

/// Filtres de la liste ; `null` = tous.
typedef PlansFilter = ({String? zone, bool? active});

class PlansFilterNotifier extends Notifier<PlansFilter> {
  @override
  PlansFilter build() => (zone: null, active: null);

  void selectZone(String? zone) => state = (zone: zone, active: state.active);
  void selectActive({required bool? active}) => state = (zone: state.zone, active: active);
}

final plansFilterProvider = NotifierProvider<PlansFilterNotifier, PlansFilter>(PlansFilterNotifier.new);

final FutureProvider<List<PlanModel>> plansProvider = FutureProvider.autoDispose<List<PlanModel>>((ref) async {
  final filter = ref.watch(plansFilterProvider);
  return (await ref.watch(plansRepositoryProvider).getAll(zone: filter.zone, active: filter.active)).getOrThrow();
});

final AsyncNotifierProvider<PlansController, void> plansControllerProvider =
    AsyncNotifierProvider.autoDispose<PlansController, void>(PlansController.new);
