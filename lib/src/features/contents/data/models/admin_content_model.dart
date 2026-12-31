import 'package:ivistream_dashboard_admin/src/features/country/country.dart';
import 'package:ivistream_dashboard_admin/src/features/person/person.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/producers.dart';

List<T>? _list<T>(Object? raw, T Function(Map<String, dynamic>) parse) =>
    (raw as List?)?.map((e) => parse(Map<String, dynamic>.from(e as Map))).toList();

/// Contenu du catalogue (film, série, documentaire, court-métrage).
class AdminContentModel {
  const AdminContentModel({
    this.id,
    this.title,
    this.slug,
    this.type,
    this.status,
    this.access,
    this.maturity,
    this.releaseYear,
    this.posterUrl,
    this.bannerUrl,
    this.description,
    this.producerId,
    this.rentalDurationHours,
    this.rentalPrice,
    this.metadata,
    this.createdAt,
    this.publishedAt,
    this.country,
    this.isGlobal = true,
    this.producer,
    this.genres,
    this.videos,
    this.seasons,
    this.persons,
  });

  factory AdminContentModel.fromJson(Map<String, dynamic> json) => AdminContentModel(
    id: json['id']?.toString(),
    title: json['title']?.toString(),
    slug: json['slug']?.toString(),
    type: json['type']?.toString() ?? 'movie',
    status: json['status']?.toString() ?? 'draft',
    access: json['access']?.toString() ?? 'free',
    maturity: json['maturity']?.toString(),
    releaseYear: (json['release_year'] as num?)?.toInt(),
    posterUrl: json['poster_url']?.toString(),
    bannerUrl: json['banner_url']?.toString(),
    description: json['description']?.toString(),
    producerId: json['producer_id']?.toString(),
    rentalDurationHours: (json['rental_duration_hours'] as num?)?.toInt(),
    rentalPrice: json['rental_price'] as num?,
    metadata: json['metadata'] is Map ? Map<String, dynamic>.from(json['metadata'] as Map) : null,
    createdAt: json['created_at']?.toString(),
    publishedAt: json['published_at']?.toString(),
    country: json['origin_country'] is Map
        ? CountryModel.fromJson(Map<String, dynamic>.from(json['origin_country'] as Map))
        : null,
    isGlobal: json['is_global'] as bool? ?? true,
    producer: json['producers'] is Map
        ? AdminProducerModel.fromJson(Map<String, dynamic>.from(json['producers'] as Map))
        : null,
    genres: _list(json['genres'], ContentGenreModel.fromJson),
    videos: _list(json['content_videos'], ContentVideoModel.fromJson),
    seasons: _list(json['seasons'], SeasonModel.fromJson),
    persons: _list(json['persons'], PersonModel.fromJson),
  );

  final String? id;
  final String? title;
  final String? slug;

  /// movie | series | documentary | short
  final String? type;

  /// draft | processing | scheduled | published | archived
  final String? status;

  /// free | premium | rental
  final String? access;
  final String? maturity;
  final int? releaseYear;
  final String? posterUrl;
  final String? bannerUrl;
  final String? description;
  final String? producerId;
  final int? rentalDurationHours;
  final num? rentalPrice;
  final Map<String, dynamic>? metadata;
  final String? createdAt;
  final String? publishedAt;
  final CountryModel? country;

  /// `false` → visible uniquement dans les pays de `/availability`.
  final bool isGlobal;

  // Jointures
  final AdminProducerModel? producer;
  final List<ContentGenreModel>? genres;
  final List<ContentVideoModel>? videos;
  final List<SeasonModel>? seasons;
  final List<PersonModel>? persons;

  List<PersonModel> get directors => persons?.where((p) => p.role == 'director').toList() ?? const [];
  List<PersonModel> get actors => persons?.where((p) => p.role == 'actor').toList() ?? const [];

  bool get isMovie => type == 'movie';
  bool get isSeries => type == 'series';
  bool get isPremium => access == 'premium';
  bool get isPublished => status == 'published';
  bool get isArchived => status == 'archived';
  bool get isScheduled => status == 'scheduled';

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    if (title != null) 'title': title,
    if (type != null) 'type': type,
    if (status != null) 'status': status,
    if (access != null) 'access': access,
    if (maturity != null) 'maturity': maturity,
    if (releaseYear != null) 'release_year': releaseYear,
    if (description != null) 'description': description,
    if (producerId != null) 'producerId': producerId,
    if (genres != null) 'genres': genres!.map((g) => g.id).toList(),
  };

  AdminContentModel copyWith({String? status, num? rentalPrice, List<ContentGenreModel>? genres}) => AdminContentModel(
    id: id,
    title: title,
    slug: slug,
    type: type,
    status: status ?? this.status,
    access: access,
    maturity: maturity,
    releaseYear: releaseYear,
    posterUrl: posterUrl,
    bannerUrl: bannerUrl,
    description: description,
    producerId: producerId,
    rentalDurationHours: rentalDurationHours,
    rentalPrice: rentalPrice ?? this.rentalPrice,
    metadata: metadata,
    createdAt: createdAt,
    publishedAt: publishedAt,
    country: country,
    isGlobal: isGlobal,
    producer: producer,
    genres: genres ?? this.genres,
    videos: videos,
    seasons: seasons,
    persons: persons,
  );
}

class ContentGenreModel {
  const ContentGenreModel({this.id, this.name, this.slug});

  factory ContentGenreModel.fromJson(Map<String, dynamic> json) =>
      ContentGenreModel(id: json['id']?.toString(), name: json['name']?.toString(), slug: json['slug']?.toString());

  final String? id;
  final String? name;
  final String? slug;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'slug': slug};

  ContentGenreModel copyWith({String? name}) => ContentGenreModel(id: id, name: name ?? this.name, slug: slug);
}

/// Vidéo rattachée à un contenu.
class ContentVideoModel {
  const ContentVideoModel({
    this.id,
    this.role,
    this.position,
    this.videoId,
    this.status,
    this.title,
    this.durationSeconds,
    this.resolution,
    this.thumbnailUrl,
  });

  factory ContentVideoModel.fromJson(Map<String, dynamic> json) => ContentVideoModel(
    id: json['id']?.toString(),
    role: json['role']?.toString(),
    position: (json['position'] as num?)?.toInt(),
    videoId: json['videoId']?.toString(),
    status: json['status']?.toString(),
    title: json['title']?.toString(),
    durationSeconds: (json['durationSeconds'] as num?)?.toInt(),
    resolution: json['resolution']?.toString(),
    thumbnailUrl: json['thumbnailUrl']?.toString(),
  );

  final String? id;

  /// main | trailer | preview | recap
  final String? role;
  final int? position;
  final String? videoId;
  final String? status;
  final String? title;
  final int? durationSeconds;
  final String? resolution;
  final String? thumbnailUrl;

  bool get isMain => role == 'main';
  bool get isReady => status == 'ready';
  Duration? get duration => durationSeconds == null ? null : Duration(seconds: durationSeconds!);

  Map<String, dynamic> toJson() => {
    'id': id,
    'role': role,
    'position': position,
    'videoId': videoId,
    'status': status,
    'title': title,
    'durationSeconds': durationSeconds,
    'resolution': resolution,
    'thumbnailUrl': thumbnailUrl,
  };

  ContentVideoModel copyWith({String? status}) => ContentVideoModel(
    id: id,
    role: role,
    position: position,
    videoId: videoId,
    status: status ?? this.status,
    title: title,
    durationSeconds: durationSeconds,
    resolution: resolution,
    thumbnailUrl: thumbnailUrl,
  );
}

class SeasonModel {
  const SeasonModel({this.id, this.number, this.title, this.posterUrl, this.episodes});

  factory SeasonModel.fromJson(Map<String, dynamic> json) => SeasonModel(
    id: json['id']?.toString(),
    number: (json['number'] as num?)?.toInt(),
    title: json['title']?.toString(),
    posterUrl: json['posterUrl']?.toString(),
    episodes: _list(json['episodes'], EpisodeModel.fromJson),
  );

  final String? id;
  final int? number;
  final String? title;
  final String? posterUrl;
  final List<EpisodeModel>? episodes;

  Map<String, dynamic> toJson() => {
    if (number != null) 'number': number,
    if (title != null && title!.isNotEmpty) 'title': title,
  };

  SeasonModel copyWith({String? title, List<EpisodeModel>? episodes}) => SeasonModel(
    id: id,
    number: number,
    title: title ?? this.title,
    posterUrl: posterUrl,
    episodes: episodes ?? this.episodes,
  );
}

class EpisodeModel {
  const EpisodeModel({
    this.id,
    this.number,
    this.title,
    this.description,
    this.thumbnailUrl,
    this.videoStatus,
    this.durationSeconds,
    this.availableAt,
    this.videoId,
  });

  factory EpisodeModel.fromJson(Map<String, dynamic> json) => EpisodeModel(
    id: json['id']?.toString(),
    number: (json['number'] as num?)?.toInt(),
    title: json['title']?.toString(),
    description: json['description']?.toString(),
    thumbnailUrl: json['thumbnailUrl']?.toString(),
    videoStatus: json['videoStatus']?.toString(),
    durationSeconds: (json['durationSeconds'] as num?)?.toInt(),
    availableAt: json['availableAt']?.toString(),
    videoId: json['video_id']?.toString(),
  );

  final String? id;
  final int? number;
  final String? title;
  final String? description;
  final String? thumbnailUrl;
  final String? videoStatus;
  final int? durationSeconds;

  /// Date ISO à partir de laquelle l'épisode est lisible (`null` = immédiatement).
  final String? availableAt;

  /// Présent uniquement dans le détail du contenu (pas dans `/seasons`).
  final String? videoId;

  Duration? get duration => durationSeconds == null ? null : Duration(seconds: durationSeconds!);

  Map<String, dynamic> toJson() => {
    'id': id,
    'number': number,
    'title': title,
    'description': description,
    'thumbnailUrl': thumbnailUrl,
    'videoStatus': videoStatus,
    'durationSeconds': durationSeconds,
    'availableAt': availableAt,
    'video_id': videoId,
  };

  EpisodeModel copyWith({String? title}) => EpisodeModel(
    id: id,
    number: number,
    title: title ?? this.title,
    description: description,
    thumbnailUrl: thumbnailUrl,
    videoStatus: videoStatus,
    durationSeconds: durationSeconds,
    availableAt: availableAt,
    videoId: videoId,
  );
}

/// Statistiques d'audience d'un contenu.
class StatContentModel {
  const StatContentModel({
    this.totalViews = 0,
    this.totalWatchMinutes = 0,
    this.averageWatchMinutes = 0,
    this.uniqueViewers = 0,
    this.completionRate = 0,
  });

  factory StatContentModel.fromJson(Map<String, dynamic> json) => StatContentModel(
    totalViews: json['totalViews'] as num? ?? 0,
    totalWatchMinutes: json['totalWatchMinutes'] as num? ?? 0,
    averageWatchMinutes: json['averageWatchMinutes'] as num? ?? 0,
    uniqueViewers: json['uniqueViewers'] as num? ?? 0,
    completionRate: json['completionRate'] as num? ?? 0,
  );

  final num totalViews;
  final num totalWatchMinutes;
  final num averageWatchMinutes;
  final num uniqueViewers;
  final num completionRate;

  Map<String, dynamic> toJson() => {
    'totalViews': totalViews,
    'totalWatchMinutes': totalWatchMinutes,
    'averageWatchMinutes': averageWatchMinutes,
    'uniqueViewers': uniqueViewers,
    'completionRate': completionRate,
  };

  StatContentModel copyWith({num? totalViews}) => StatContentModel(
    totalViews: totalViews ?? this.totalViews,
    totalWatchMinutes: totalWatchMinutes,
    averageWatchMinutes: averageWatchMinutes,
    uniqueViewers: uniqueViewers,
    completionRate: completionRate,
  );
}
