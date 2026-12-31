/// Vidéo prête de la bibliothèque, réutilisable sur un autre contenu.
class LibraryVideoModel {
  const LibraryVideoModel({
    required this.id,
    this.title,
    this.durationSeconds,
    this.resolution,
    this.createdAt,
    this.thumbnailUrl,
    this.usedBy = const [],
  });

  factory LibraryVideoModel.fromJson(Map<String, dynamic> json) => LibraryVideoModel(
    id: json['id']?.toString() ?? '',
    title: json['title']?.toString(),
    durationSeconds: (json['durationSeconds'] as num?)?.toInt(),
    resolution: json['resolution']?.toString(),
    createdAt: json['createdAt']?.toString(),
    thumbnailUrl: json['thumbnailUrl']?.toString(),
    usedBy: [
      for (final usage in json['usedBy'] as List? ?? const [])
        if (usage is Map && usage['title'] != null) usage['title'].toString(),
    ],
  );

  final String id;
  final String? title;
  final int? durationSeconds;
  final String? resolution;
  final String? createdAt;
  final String? thumbnailUrl;

  /// Titres des contenus et épisodes qui utilisent la vidéo.
  final List<String> usedBy;

  Duration? get duration => durationSeconds == null ? null : Duration(seconds: durationSeconds!);

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'durationSeconds': durationSeconds,
    'resolution': resolution,
    'createdAt': createdAt,
    'thumbnailUrl': thumbnailUrl,
    'usedBy': [
      for (final title in usedBy) {'title': title},
    ],
  };
}

/// Asset présent sur le compte Mux, importé ou non dans la bibliothèque.
class MuxAssetModel {
  const MuxAssetModel({
    required this.assetId,
    this.title,
    this.status,
    this.durationSeconds,
    this.resolution,
    this.createdAt,
    this.thumbnailUrl,
    this.videoId,
  });

  factory MuxAssetModel.fromJson(Map<String, dynamic> json) => MuxAssetModel(
    assetId: json['assetId']?.toString() ?? '',
    title: json['title']?.toString(),
    status: json['status']?.toString(),
    durationSeconds: (json['durationSeconds'] as num?)?.toInt(),
    resolution: json['resolution']?.toString(),
    createdAt: json['createdAt']?.toString(),
    thumbnailUrl: json['thumbnailUrl']?.toString(),
    videoId: json['videoId']?.toString(),
  );

  final String assetId;
  final String? title;

  /// ready | preparing | errored
  final String? status;
  final int? durationSeconds;
  final String? resolution;
  final String? createdAt;
  final String? thumbnailUrl;

  /// Non nul = déjà importé.
  final String? videoId;

  bool get isReady => status == 'ready';
  bool get isImported => videoId != null;
  Duration? get duration => durationSeconds == null ? null : Duration(seconds: durationSeconds!);

  Map<String, dynamic> toJson() => {
    'assetId': assetId,
    'title': title,
    'status': status,
    'durationSeconds': durationSeconds,
    'resolution': resolution,
    'createdAt': createdAt,
    'thumbnailUrl': thumbnailUrl,
    'videoId': videoId,
  };
}

/// Vidéo existante à rattacher : ligne de la bibliothèque OU asset Mux.
class ExistingVideoRef {
  const ExistingVideoRef.library(String this.videoId) : muxAssetId = null;
  const ExistingVideoRef.mux(String this.muxAssetId) : videoId = null;

  final String? videoId;
  final String? muxAssetId;

  Map<String, dynamic> toJson() => {
    if (videoId != null) 'videoId': videoId,
    if (muxAssetId != null) 'muxAssetId': muxAssetId,
  };
}
