import 'dart:async';

import 'package:dio/dio.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/shared/extensions/extensions.dart';
import 'package:ivistream_dashboard_admin/src/shared/widgets/inputs/video_file/picked_video_file.dart';
import 'package:ivistream_dashboard_admin/src/shared/widgets/inputs/video_file/video_file_picker_stub.dart'
    if (dart.library.js_interop) 'package:ivistream_dashboard_admin/src/shared/widgets/inputs/video_file/video_file_picker_web.dart';

/// Ticket d'upload renvoyé par le backend : où envoyer le fichier.
class VideoUploadTicket {
  const VideoUploadTicket({required this.videoId, required this.uploadUrl});

  final String videoId;
  final String uploadUrl;
}

/// Statut d'une vidéo côté backend pendant le traitement.
class VideoUploadStatus {
  const VideoUploadStatus({
    required this.status,
    this.playbackId,
    this.durationSeconds,
    this.thumbnailUrl,
    this.errorMessage,
  });

  final String status; // pending | uploading | transcoding | ready | failed
  final String? playbackId;
  final int? durationSeconds;
  final String? thumbnailUrl;
  final String? errorMessage;

  bool get isReady => status == 'ready';
  bool get isFailed => status == 'failed';
}

/// Résultat final, une fois la vidéo prête.
class VideoUploadResult {
  const VideoUploadResult({required this.videoId, this.playbackId, this.durationSeconds, this.thumbnailUrl});

  final String videoId;
  final String? playbackId;
  final int? durationSeconds;
  final String? thumbnailUrl;
}

/// Champ d'upload vidéo resumable en chunks (film, épisode, trailer, aperçu).
///
/// Le widget ne connaît PAS l'API : la feature lui fournit [initiateUpload]
/// (ticket d'upload) et [fetchStatus] (polling). L'envoi des chunks se fait
/// avec un Dio nu pour ne jamais transmettre les cookies/token admin à Mux.
///
/// Web uniquement (sélection de fichier via `package:web`).
class VideoUploadField extends StatefulWidget {
  const VideoUploadField({
    super.key,
    required this.initiateUpload,
    required this.fetchStatus,
    required this.onCompleted,
    this.label,
  });

  final Future<VideoUploadTicket> Function(String fileName) initiateUpload;
  final Future<VideoUploadStatus> Function(String videoId) fetchStatus;
  final ValueChanged<VideoUploadResult?> onCompleted;
  final String? label;

  @override
  State<VideoUploadField> createState() => _VideoUploadFieldState();
}

enum _UploadState { idle, initiating, uploading, processing, ready, failed }

class _VideoUploadFieldState extends State<VideoUploadField> {
  // Multiple de 256 Ko (protocole resumable GCS utilisé par Mux).
  static const int _chunkSize = 5 * 1024 * 1024;
  static const int _maxConsecutiveFailures = 5;
  static const int _maxPollAttempts = 200; // ~10 min

  _UploadState _state = _UploadState.idle;
  double _progress = 0;
  String? _fileName;
  String? _error;
  Timer? _pollTimer;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    _pollTimer?.cancel();
    super.dispose();
  }

  void _set(VoidCallback fn) {
    if (mounted) setState(fn);
  }

  Future<void> _pickAndUpload() async {
    final file = await pickVideoFile();
    if (file == null) return;

    _set(() {
      _state = _UploadState.initiating;
      _fileName = file.name;
      _error = null;
      _progress = 0;
    });
    widget.onCompleted(null);

    try {
      final ticket = await widget.initiateUpload(file.name);
      _set(() => _state = _UploadState.uploading);
      await _uploadInChunks(ticket.uploadUrl, file);
      if (_disposed) return;
      _set(() => _state = _UploadState.processing);
      _startPolling(ticket.videoId);
    } on Object catch (e) {
      _set(() {
        _state = _UploadState.failed;
        _error = mounted ? '${context.l10n.uploadFailed} : ${e.toLocalizedMessage(context)}' : null;
      });
    }
  }

  Future<void> _uploadInChunks(String uploadUrl, PickedVideoFile file) async {
    final total = file.size;
    var offset = 0;
    var failures = 0;
    final uploadDio = Dio();
    try {
      while (offset < total) {
        if (_disposed) return;
        final end = (offset + _chunkSize < total) ? offset + _chunkSize : total;
        try {
          final bytes = await file.read(offset, end);
          final response = await uploadDio.put<dynamic>(
            uploadUrl,
            data: bytes,
            options: Options(
              headers: {Headers.contentLengthHeader: bytes.length, 'Content-Range': 'bytes $offset-${end - 1}/$total'},
              // 308 = chunk reçu, upload pas terminé (ce n'est pas une erreur).
              validateStatus: (s) => s == 200 || s == 201 || s == 308,
            ),
          );
          failures = 0;
          offset = (response.statusCode == 308) ? _confirmedOffset(response, fallback: end) : total;
          _set(() => _progress = offset / total);
        } on Object {
          failures++;
          if (failures > _maxConsecutiveFailures) rethrow;
          await Future<void>.delayed(Duration(seconds: failures * 2));
          final confirmed = await _probeOffset(uploadDio, uploadUrl, total);
          if (confirmed != null) offset = confirmed;
        }
      }
    } finally {
      uploadDio.close();
    }
  }

  int _confirmedOffset(Response<dynamic> response, {required int fallback}) {
    final range = response.headers.value('range'); // bytes=0-5242879
    final match = range == null ? null : RegExp(r'bytes=\d+-(\d+)').firstMatch(range);
    return match != null ? int.parse(match.group(1)!) + 1 : fallback;
  }

  /// Demande à Mux ce qu'il a réellement reçu (après une coupure réseau).
  Future<int?> _probeOffset(Dio dio, String uploadUrl, int total) async {
    try {
      final response = await dio.put<dynamic>(
        uploadUrl,
        options: Options(
          headers: {Headers.contentLengthHeader: 0, 'Content-Range': 'bytes */$total'},
          validateStatus: (s) => s == 200 || s == 201 || s == 308,
        ),
      );
      if (response.statusCode != 308) return total;
      return _confirmedOffset(response, fallback: 0);
    } on Object {
      return null;
    }
  }

  void _startPolling(String videoId) {
    var attempts = 0;
    var inFlight = false;
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      if (inFlight) return; // pas de requêtes qui se chevauchent
      attempts++;
      if (attempts > _maxPollAttempts) {
        timer.cancel();
        _set(() {
          _state = _UploadState.failed;
          _error = context.l10n.uploadTooLong;
        });
        return;
      }
      inFlight = true;
      try {
        final status = await widget.fetchStatus(videoId);
        if (status.isReady) {
          timer.cancel();
          _set(() => _state = _UploadState.ready);
          widget.onCompleted(
            VideoUploadResult(
              videoId: videoId,
              playbackId: status.playbackId,
              durationSeconds: status.durationSeconds,
              thumbnailUrl: status.thumbnailUrl,
            ),
          );
        } else if (status.isFailed) {
          timer.cancel();
          _set(() {
            _state = _UploadState.failed;
            _error = status.errorMessage ?? context.l10n.uploadProcessingFailed;
          });
        }
      } on Object {
        // erreur réseau ponctuelle : on retente au prochain tick
      } finally {
        inFlight = false;
      }
    });
  }

  void _reset() {
    _pollTimer?.cancel();
    _set(() {
      _state = _UploadState.idle;
      _error = null;
      _progress = 0;
    });
    widget.onCompleted(null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(widget.label!, style: context.textTheme.labelLarge),
          const SizedBox(height: 8),
        ],
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _state == _UploadState.failed ? scheme.error : scheme.outline),
          ),
          child: switch (_state) {
            _UploadState.idle => Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: _pickAndUpload,
                icon: const Icon(LucideIcons.upload, size: 18),
                label: Text(l10n.uploadChooseVideo),
              ),
            ),
            _UploadState.initiating => _Busy(label: l10n.uploadPreparing),
            _UploadState.uploading => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(LucideIcons.fileVideo, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_fileName ?? '', overflow: TextOverflow.ellipsis)),
                    Text('${(_progress * 100).toStringAsFixed(0)} %', style: context.textTheme.labelLarge),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(value: _progress, minHeight: 8),
                ),
              ],
            ),
            _UploadState.processing => _Busy(label: l10n.uploadProcessing),
            _UploadState.ready => Row(
              children: [
                const Icon(LucideIcons.circleCheck, color: Color(0xFF10B981)),
                const SizedBox(width: 8),
                Expanded(child: Text(l10n.uploadReady, style: context.textTheme.labelLarge)),
                TextButton(onPressed: _reset, child: Text(l10n.uploadReplace)),
              ],
            ),
            _UploadState.failed => Row(
              children: [
                Icon(LucideIcons.circleAlert, color: scheme.error),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(_error ?? l10n.errorUnknown, style: TextStyle(color: scheme.error)),
                ),
                OutlinedButton(onPressed: _reset, child: Text(l10n.commonRetry)),
              ],
            ),
          },
        ),
      ],
    );
  }
}

class _Busy extends StatelessWidget {
  const _Busy({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)),
      const SizedBox(width: 12),
      Expanded(child: Text(label)),
    ],
  );
}
