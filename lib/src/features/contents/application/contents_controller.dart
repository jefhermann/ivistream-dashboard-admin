import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/application/contents_providers.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/data/data.dart';

/// Actions sur les contenus. L'écran écoute l'état avec `ref.listen`
/// (erreur → snackbar) et lit le retour des méthodes pour naviguer.
class ContentsController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  ContentsRepository get _repository => ref.read(contentsRepositoryProvider);

  /// Renvoie le contenu créé (ou `null` en cas d'échec).
  Future<AdminContentModel?> create(CreateContentModel body) async {
    AdminContentModel? created;
    await _run(() async {
      created = (await _repository.create(body)).getOrThrow();
      ref.invalidate(contentsProvider);
    });
    return created;
  }

  Future<bool> updateContent(String id, CreateContentModel body) => _run(() async {
    (await _repository.update(id, body)).getOrThrow();
    _refresh(id);
  });

  Future<bool> publish(String id) => _run(() async {
    (await _repository.publish(id)).getOrThrow();
    _refresh(id);
  });

  Future<bool> archive(String id) => _run(() async {
    (await _repository.archive(id)).getOrThrow();
    _refresh(id);
  });

  Future<bool> updateRentalPrice(String id, num price) => _run(() async {
    (await _repository.updateRentalPrice(id, price)).getOrThrow();
    ref.invalidate(contentDetailsProvider(id));
  });

  Future<bool> addSeason(String id, {required int number, String? title}) => _run(() async {
    (await _repository.addSeason(id, number: number, title: title)).getOrThrow();
    ref.invalidate(contentSeasonsProvider(id));
  });

  /// À appeler après un upload vidéo terminé.
  void videosChanged(String id) => ref
    ..invalidate(contentVideosProvider(id))
    ..invalidate(contentSeasonsProvider(id))
    ..invalidate(contentDetailsProvider(id));

  void _refresh(String id) => ref
    ..invalidate(contentsProvider)
    ..invalidate(contentDetailsProvider(id));

  /// Renvoie `true` si l'action a réussi.
  Future<bool> _run(Future<void> Function() action) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
    return !state.hasError;
  }
}
