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

  /// [publishAt] future → programme la sortie (ou change sa date).
  Future<bool> publish(String id, {DateTime? publishAt}) => _run(() async {
    (await _repository.publish(id, publishAt: publishAt)).getOrThrow();
    _refresh(id);
  });

  Future<bool> cancelSchedule(String id) => _run(() async {
    (await _repository.cancelSchedule(id)).getOrThrow();
    _refresh(id);
  });

  Future<bool> archive(String id) => _run(() async {
    (await _repository.archive(id)).getOrThrow();
    _refresh(id);
  });

  /// Enregistre les prix de [prices] et retire ceux des zones [removedZones]
  /// (de la saison [seasonId], sinon du contenu).
  Future<bool> savePrices(
    String id, {
    List<ContentPriceModel> prices = const [],
    List<String> removedZones = const [],
    String? seasonId,
  }) => _run(() async {
    try {
      if (prices.isNotEmpty) (await _repository.setPrices(id, prices)).getOrThrow();
      if (removedZones.isNotEmpty) (await _repository.removePrices(id, removedZones, seasonId: seasonId)).getOrThrow();
    } finally {
      // Même si le second appel échoue, le premier a pu passer.
      ref.invalidate(contentPricesProvider(id));
    }
  });

  Future<bool> addCountries(String id, List<String> codes) => _run(() async {
    (await _repository.addAvailability(id, codes)).getOrThrow();
    ref.invalidate(contentAvailabilityProvider(id));
  });

  Future<bool> removeCountry(String id, String code) => _run(() async {
    (await _repository.removeAvailability(id, [code])).getOrThrow();
    ref.invalidate(contentAvailabilityProvider(id));
  });

  Future<bool> addSeason(String id, {required int number, String? title}) => _run(() async {
    (await _repository.addSeason(id, number: number, title: title)).getOrThrow();
    ref.invalidate(contentSeasonsProvider(id));
  });

  Future<bool> updateSeason(String id, String seasonId, Map<String, dynamic> changes) => _run(() async {
    (await _repository.updateSeason(seasonId, changes)).getOrThrow();
    videosChanged(id);
  });

  Future<bool> createEpisode(
    String id,
    String seasonId, {
    required int number,
    required String title,
    String? description,
    DateTime? availableAt,
  }) => _run(() async {
    (await _repository.createEpisode(
      seasonId,
      number: number,
      title: title,
      description: description,
      availableAt: availableAt,
    )).getOrThrow();
    videosChanged(id);
  });

  Future<bool> updateEpisode(String id, String episodeId, Map<String, dynamic> changes) => _run(() async {
    (await _repository.updateEpisode(episodeId, changes)).getOrThrow();
    videosChanged(id);
  });

  /// [segment] : main | trailers | previews
  Future<bool> attachVideo(String id, {required String segment, required ExistingVideoRef video}) => _run(() async {
    (await _repository.attachVideo(id, segment: segment, video: video)).getOrThrow();
    videosChanged(id);
  });

  Future<bool> attachEpisodeVideo(
    String id, {
    required int seasonNumber,
    required int episodeNumber,
    required String title,
    required ExistingVideoRef video,
    String? description,
    DateTime? availableAt,
  }) => _run(() async {
    (await _repository.attachEpisodeVideo(
      id,
      seasonNumber: seasonNumber,
      episodeNumber: episodeNumber,
      title: title,
      video: video,
      description: description,
      availableAt: availableAt,
    )).getOrThrow();
    videosChanged(id);
  });

  Future<bool> importMuxAsset(String assetId) => _run(() async {
    (await _repository.importMuxAsset(assetId)).getOrThrow();
    ref
      ..invalidate(muxAssetsProvider)
      ..invalidate(videoLibraryProvider);
  });

  Future<bool> updateMarkers(String videoId, VideoMarkersModel markers) => _run(() async {
    (await _repository.updateMarkers(videoId, markers)).getOrThrow();
    ref.invalidate(videoStatusProvider(videoId));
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
