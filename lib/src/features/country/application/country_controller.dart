import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/country/application/country_providers.dart';
import 'package:ivistream_dashboard_admin/src/features/country/data/data.dart';

/// Actions sur les pays. L'écran écoute l'état avec `ref.listen`.
class CountryController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> create(CountryModel country) => _run(() async {
    (await ref.read(countryRepositoryProvider).create(country)).getOrThrow();
  });

  Future<void> updateCountry(String code, CountryModel country) => _run(() async {
    (await ref.read(countryRepositoryProvider).update(code, country)).getOrThrow();
  });

  /// Réservé au super admin par l'API.
  Future<void> delete(String code) => _run(() async {
    (await ref.read(countryRepositoryProvider).delete(code)).getOrThrow();
  });

  Future<void> _run(Future<void> Function() action) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
    if (!state.hasError) ref.invalidate(countriesProvider);
  }
}
