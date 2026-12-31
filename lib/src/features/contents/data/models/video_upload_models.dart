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
    this.markers = const VideoMarkersModel(),
  });

  factory VideoStatusModel.fromJson(Map<String, dynamic> json) => VideoStatusModel(
    status: json['status']?.toString() ?? 'pending',
    playbackId: json['mux_playback_id']?.toString(),
    durationSeconds: (json['duration_seconds'] as num?)?.round(),
    thumbnailUrl: json['thumbnailUrl']?.toString(),
    errorMessage: json['error_message']?.toString(),
    markers: VideoMarkersModel.fromJson(json),
  );

  final String status;
  final String? playbackId;
  final int? durationSeconds;
  final String? thumbnailUrl;
  final String? errorMessage;
  final VideoMarkersModel markers;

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
    markers: markers,
  );
}

/// Marqueurs de lecture (secondes) : « Passer l'intro » et générique de fin.
class VideoMarkersModel {
  const VideoMarkersModel({this.introStart, this.introEnd, this.creditsStart});

  factory VideoMarkersModel.fromJson(Map<String, dynamic> json) => VideoMarkersModel(
    introStart: (json['intro_start_seconds'] as num?)?.toInt(),
    introEnd: (json['intro_end_seconds'] as num?)?.toInt(),
    creditsStart: (json['credits_start_seconds'] as num?)?.toInt(),
  );

  final int? introStart;
  final int? introEnd;
  final int? creditsStart;

  /// Corps du PATCH : `null` retire le marqueur.
  Map<String, dynamic> toJson() => {
    'introStartSeconds': introStart,
    'introEndSeconds': introEnd,
    'creditsStartSeconds': creditsStart,
  };
}
