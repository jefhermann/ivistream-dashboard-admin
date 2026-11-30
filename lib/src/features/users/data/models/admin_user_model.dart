/// Abonné de la plateforme (vue admin).
class AdminUserModel {
  const AdminUserModel({
    required this.id,
    required this.email,
    this.fullName,
    this.phone,
    this.countryCode,
    this.isActive = true,
    this.emailVerified = false,
    this.trialStatus,
    this.trialStartedAt,
    this.trialEndsAt,
    this.trialDurationDays,
    this.createdAt,
    this.lastSignInAt,
    this.profiles,
    this.subscription,
    this.paymentsCount,
  });

  factory AdminUserModel.fromJson(Map<String, dynamic> json) => AdminUserModel(
    id: json['id']?.toString() ?? '',
    email: json['email']?.toString() ?? '',
    fullName: json['full_name']?.toString(),
    phone: json['phone']?.toString(),
    countryCode: json['country_code']?.toString(),
    isActive: json['is_active'] as bool? ?? true,
    emailVerified: json['email_verified'] as bool? ?? false,
    trialStatus: json['trial_status']?.toString(),
    trialStartedAt: json['trial_started_at']?.toString(),
    trialEndsAt: json['trial_ends_at']?.toString(),
    trialDurationDays: (json['trial_duration_days'] as num?)?.toInt(),
    createdAt: json['created_at']?.toString(),
    lastSignInAt: json['last_sign_in_at']?.toString(),
    profiles: (json['profiles'] as List?)
        ?.map((p) => UserProfileModel.fromJson(Map<String, dynamic>.from(p as Map)))
        .toList(),
    subscription: json['subscription'] is Map
        ? UserSubscriptionModel.fromJson(Map<String, dynamic>.from(json['subscription'] as Map))
        : null,
    paymentsCount: (json['payments_count'] as num?)?.toInt(),
  );

  final String id;
  final String email;
  final String? fullName;
  final String? phone;
  final String? countryCode;
  final bool isActive;
  final bool emailVerified;

  /// available | active | expired | converted
  final String? trialStatus;
  final String? trialStartedAt;
  final String? trialEndsAt;
  final int? trialDurationDays;
  final String? createdAt;
  final String? lastSignInAt;

  // Champs du détail
  final List<UserProfileModel>? profiles;
  final UserSubscriptionModel? subscription;
  final int? paymentsCount;

  String get displayName => (fullName?.trim().isNotEmpty ?? false) ? fullName!.trim() : email;

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'full_name': fullName,
    'phone': phone,
    'country_code': countryCode,
    'is_active': isActive,
    'email_verified': emailVerified,
    'trial_status': trialStatus,
    'trial_started_at': trialStartedAt,
    'trial_ends_at': trialEndsAt,
    'trial_duration_days': trialDurationDays,
    'created_at': createdAt,
    'last_sign_in_at': lastSignInAt,
  };

  AdminUserModel copyWith({bool? isActive, String? trialStatus, String? trialEndsAt}) => AdminUserModel(
    id: id,
    email: email,
    fullName: fullName,
    phone: phone,
    countryCode: countryCode,
    isActive: isActive ?? this.isActive,
    emailVerified: emailVerified,
    trialStatus: trialStatus ?? this.trialStatus,
    trialStartedAt: trialStartedAt,
    trialEndsAt: trialEndsAt ?? this.trialEndsAt,
    trialDurationDays: trialDurationDays,
    createdAt: createdAt,
    lastSignInAt: lastSignInAt,
    profiles: profiles,
    subscription: subscription,
    paymentsCount: paymentsCount,
  );
}

class UserProfileModel {
  const UserProfileModel({required this.id, required this.name, this.isChild = false, this.isPrimary = false});

  factory UserProfileModel.fromJson(Map<String, dynamic> json) => UserProfileModel(
    id: json['id']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    isChild: json['is_child'] as bool? ?? false,
    isPrimary: json['is_primary'] as bool? ?? false,
  );

  final String id;
  final String name;
  final bool isChild;
  final bool isPrimary;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'is_child': isChild, 'is_primary': isPrimary};

  UserProfileModel copyWith({String? name}) =>
      UserProfileModel(id: id, name: name ?? this.name, isChild: isChild, isPrimary: isPrimary);
}

class UserSubscriptionModel {
  const UserSubscriptionModel({required this.id, required this.status, this.expiresAt, this.plan});

  factory UserSubscriptionModel.fromJson(Map<String, dynamic> json) => UserSubscriptionModel(
    id: json['id']?.toString() ?? '',
    status: json['status']?.toString() ?? '',
    expiresAt: json['expires_at']?.toString(),
    plan: json['plans'] is Map ? Map<String, dynamic>.from(json['plans'] as Map) : null,
  );

  final String id;
  final String status;
  final String? expiresAt;
  final Map<String, dynamic>? plan;

  String? get planName => plan?['name']?.toString();
  String? get planType => plan?['type']?.toString();

  Map<String, dynamic> toJson() => {'id': id, 'status': status, 'expires_at': expiresAt, 'plans': plan};

  UserSubscriptionModel copyWith({String? status}) =>
      UserSubscriptionModel(id: id, status: status ?? this.status, expiresAt: expiresAt, plan: plan);
}
