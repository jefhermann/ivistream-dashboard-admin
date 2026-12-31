import 'package:ivistream_dashboard_admin/src/core/core.dart';
import 'package:ivistream_dashboard_admin/src/features/contents/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Adapte le repository au `VideoUploadField` partagé (callbacks d'upload).
/// Les erreurs remontent sous forme de `Failure` (levées).
class ContentUploader {
  ContentUploader(this._repository);

  final ContentsRepository _repository;

  /// [segment] : main | trailers | previews (valeurs attendues par le backend)
  Future<VideoUploadTicket> initiateVideo(
    String contentId, {
    required String segment,
    required String fileName,
    String? title,
  }) async {
    final ticket = (await _repository.initiateVideoUpload(
      contentId,
      segment: segment,
      fileName: fileName,
      title: title,
    )).getOrThrow();
    return VideoUploadTicket(videoId: ticket.videoId, uploadUrl: ticket.uploadUrl);
  }

  Future<VideoUploadTicket> initiateEpisode(
    String contentId, {
    required int seasonNumber,
    required int episodeNumber,
    required String title,
    required String fileName,
    String? description,
    DateTime? availableAt,
  }) async {
    final ticket = (await _repository.initiateEpisodeUpload(
      contentId,
      seasonNumber: seasonNumber,
      episodeNumber: episodeNumber,
      title: title,
      description: description,
      availableAt: availableAt,
      fileName: fileName,
    )).getOrThrow();
    return VideoUploadTicket(videoId: ticket.videoId, uploadUrl: ticket.uploadUrl);
  }

  Future<VideoUploadStatus> status(String videoId) async {
    final s = (await _repository.getVideoStatus(videoId)).getOrThrow();
    return VideoUploadStatus(
      status: s.status,
      playbackId: s.playbackId,
      durationSeconds: s.durationSeconds,
      thumbnailUrl: s.thumbnailUrl,
      errorMessage: s.errorMessage,
    );
  }
}
