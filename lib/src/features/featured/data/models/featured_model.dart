import 'package:ivistream_dashboard_admin/src/features/contents/contents.dart';

/// Mise en avant d'un contenu sur l'accueil, sur une période donnée.
class FeaturedModel {
  const FeaturedModel({
    required this.id,
    this.state,
    this.startsAt,
    this.endsAt,
    this.position = 1,
    this.isPinned = false,
    this.content,
  });

  factory FeaturedModel.fromJson(Map<String, dynamic> json) => FeaturedModel(
    id: json['id']?.toString() ?? '',
    state: json['state']?.toString(),
    startsAt: json['starts_at']?.toString(),
    endsAt: json['ends_at']?.toString(),
    position: (json['position'] as num?)?.toInt() ?? 1,
    isPinned: json['is_pinned'] as bool? ?? false,
    content: json['contents'] is Map
        ? AdminContentModel.fromJson(Map<String, dynamic>.from(json['contents'] as Map))
        : null,
  );

  final String id;

  /// active | upcoming | expired
  final String? state;
  final String? startsAt;

  /// `null` = sans fin.
  final String? endsAt;

  /// Ordre d'affichage (1 = premier).
  final int position;

  /// Imposé à tous les profils.
  final bool isPinned;
  final AdminContentModel? content;

  Map<String, dynamic> toJson() => {
    'id': id,
    'state': state,
    'starts_at': startsAt,
    'ends_at': endsAt,
    'position': position,
    'is_pinned': isPinned,
    'contents': content?.toJson(),
  };
}
