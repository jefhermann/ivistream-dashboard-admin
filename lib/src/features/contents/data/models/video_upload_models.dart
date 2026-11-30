/// Réponse d'initiation d'upload : `{ videoId, uploadUrl }`.
class UploadTicketModel {
  const UploadTicketModel({required this.videoId, required this.uploadUrl});

  factory UploadTicketModel.fromJson(Map<String, dynamic> json) =>
      UploadTicketModel(videoId: json['videoId']?.toString() ?? '', uploadUrl: json['uploadUrl']?.toString() ?? '');

  final String videoId;
  final String uploadUrl;

  Map<String, dynamic> toJson() => {'videoId': videoId, 'uploadUrl': uploadUrl};

  UploadTicketModel copyWith({String? uploadUrl}) =>
      UploadTicketModel(videoId: videoId, uploadUrl: uploadUrl ?? this.uploadUrl);
}

/// Statut d'une vidéo en cours de traitement (`/admin/contents/videos/{id}`).
class VideoStatusModel {
  const VideoStatusModel({
    required this.status,
    this.playbackId,
    this.durationSeconds,
    this.thumbnailUrl,
    this.errorMessage,
  });

  factory VideoStatusModel.fromJson(Map<String, dynamic> json) => VideoStatusModel(
    status: json['status']?.toString() ?? 'pending',
    playbackId: json['mux_playback_id']?.toString(),
    durationSeconds: (json['duration_seconds'] as num?)?.round(),
    thumbnailUrl: json['thumbnailUrl']?.toString(),
    errorMessage: json['error_message']?.toString(),
  );

  final String status;
  final String? playbackId;
  final int? durationSeconds;
  final String? thumbnailUrl;
  final String? errorMessage;

  Map<String, dynamic> toJson() => {
    'status': status,
    'mux_playback_id': playbackId,
    'duration_seconds': durationSeconds,
    'thumbnailUrl': thumbnailUrl,
    'error_message': errorMessage,
  };

  VideoStatusModel copyWith({String? status}) => VideoStatusModel(
    status: status ?? this.status,
    playbackId: playbackId,
    durationSeconds: durationSeconds,
    thumbnailUrl: thumbnailUrl,
    errorMessage: errorMessage,
  );
}
