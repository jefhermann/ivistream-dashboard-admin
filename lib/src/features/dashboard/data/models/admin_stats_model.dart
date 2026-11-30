int _int(Object? v) => (v as num?)?.toInt() ?? 0;

/// Indicateurs globaux de la plateforme (`/admin/stats`).
class AdminStatsModel {
  const AdminStatsModel({
    this.totalUsers = 0,
    this.activeUsers = 0,
    this.totalProducers = 0,
    this.totalContents = 0,
    this.publishedContents = 0,
    this.totalViews = 0,
    this.totalWatchMinutes = 0,
    this.activeSubscriptions = 0,
    this.totalRentals = 0,
  });

  factory AdminStatsModel.fromJson(Map<String, dynamic> json) => AdminStatsModel(
    totalUsers: _int(json['total_users']),
    activeUsers: _int(json['active_users']),
    totalProducers: _int(json['total_producers']),
    totalContents: _int(json['total_contents']),
    publishedContents: _int(json['published_contents']),
    totalViews: _int(json['total_views']),
    totalWatchMinutes: _int(json['total_watch_minutes']),
    activeSubscriptions: _int(json['active_subscriptions']),
    totalRentals: _int(json['total_rentals']),
  );

  final int totalUsers;
  final int activeUsers;
  final int totalProducers;
  final int totalContents;
  final int publishedContents;
  final int totalViews;
  final int totalWatchMinutes;
  final int activeSubscriptions;
  final int totalRentals;

  Map<String, dynamic> toJson() => {
    'total_users': totalUsers,
    'active_users': activeUsers,
    'total_producers': totalProducers,
    'total_contents': totalContents,
    'published_contents': publishedContents,
    'total_views': totalViews,
    'total_watch_minutes': totalWatchMinutes,
    'active_subscriptions': activeSubscriptions,
    'total_rentals': totalRentals,
  };

  AdminStatsModel copyWith({int? totalUsers, int? activeUsers, int? totalProducers, int? totalContents}) =>
      AdminStatsModel(
        totalUsers: totalUsers ?? this.totalUsers,
        activeUsers: activeUsers ?? this.activeUsers,
        totalProducers: totalProducers ?? this.totalProducers,
        totalContents: totalContents ?? this.totalContents,
        publishedContents: publishedContents,
        totalViews: totalViews,
        totalWatchMinutes: totalWatchMinutes,
        activeSubscriptions: activeSubscriptions,
        totalRentals: totalRentals,
      );
}

/// Dernier inscrit (aperçu du tableau de bord).
class RecentUserModel {
  const RecentUserModel({required this.id, required this.email, this.fullName = '', this.trialStatus, this.createdAt});

  factory RecentUserModel.fromJson(Map<String, dynamic> json) => RecentUserModel(
    id: json['id']?.toString() ?? '',
    email: json['email']?.toString() ?? '',
    fullName: json['full_name']?.toString() ?? '',
    trialStatus: json['trial_status']?.toString(),
    createdAt: json['created_at']?.toString(),
  );

  final String id;
  final String email;
  final String fullName;
  final String? trialStatus;
  final String? createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'full_name': fullName,
    'trial_status': trialStatus,
    'created_at': createdAt,
  };

  RecentUserModel copyWith({String? fullName, String? trialStatus}) => RecentUserModel(
    id: id,
    email: email,
    fullName: fullName ?? this.fullName,
    trialStatus: trialStatus ?? this.trialStatus,
    createdAt: createdAt,
  );
}

/// Dernier contenu ajouté (aperçu du tableau de bord).
class RecentContentModel {
  const RecentContentModel({
    required this.id,
    required this.title,
    required this.type,
    this.status,
    this.posterUrl,
    this.createdAt,
  });

  factory RecentContentModel.fromJson(Map<String, dynamic> json) => RecentContentModel(
    id: json['id']?.toString() ?? '',
    title: json['title']?.toString() ?? '',
    type: json['type']?.toString() ?? '',
    status: json['status']?.toString(),
    posterUrl: json['poster_url']?.toString(),
    createdAt: json['created_at']?.toString(),
  );

  final String id;
  final String title;
  final String type;
  final String? status;
  final String? posterUrl;
  final String? createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'type': type,
    'status': status,
    'poster_url': posterUrl,
    'created_at': createdAt,
  };

  RecentContentModel copyWith({String? title, String? status}) => RecentContentModel(
    id: id,
    title: title ?? this.title,
    type: type,
    status: status ?? this.status,
    posterUrl: posterUrl,
    createdAt: createdAt,
  );
}
