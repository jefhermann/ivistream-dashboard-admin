import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/featured/application/featured_controller.dart';
import 'package:ivistream_dashboard_admin/src/features/featured/data/data.dart';

final featuredApiProvider = Provider<FeaturedApi>((ref) => FeaturedApi(ref.watch(dioProvider)));

final featuredRepositoryProvider = Provider<FeaturedRepository>(
  (ref) => FeaturedRepository(ref.watch(featuredApiProvider)),
);

/// Filtre d'état ; `null` = en cours + à venir (défaut de l'API).
class FeaturedStateNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  // ignore: use_setters_to_change_properties
  void select(String? value) => state = value;
}

final featuredStateProvider = NotifierProvider<FeaturedStateNotifier, String?>(FeaturedStateNotifier.new);

final FutureProvider<List<FeaturedModel>> featuredProvider = FutureProvider.autoDispose<List<FeaturedModel>>((
  ref,
) async {
  final state = ref.watch(featuredStateProvider);
  return (await ref.watch(featuredRepositoryProvider).getAll(state: state)).getOrThrow();
});

final AsyncNotifierProvider<FeaturedController, void> featuredControllerProvider =
    AsyncNotifierProvider.autoDispose<FeaturedController, void>(FeaturedController.new);
