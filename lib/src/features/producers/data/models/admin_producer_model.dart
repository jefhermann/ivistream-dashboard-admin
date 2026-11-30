/// Maison de production.
class AdminProducerModel {
  const AdminProducerModel({
    required this.id,
    required this.name,
    this.slug = '',
    this.description,
    this.countryCode,
    this.logoUrl,
    this.isVerified = false,
    this.createdAt,
    this.contact,
    this.email,
    this.contentsCount,
    this.members,
  });

  factory AdminProducerModel.fromJson(Map<String, dynamic> json) => AdminProducerModel(
    id: json['id']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    slug: json['slug']?.toString() ?? '',
    description: json['description']?.toString(),
    countryCode: json['country_code']?.toString(),
    logoUrl: json['logo_url']?.toString(),
    isVerified: json['is_verified'] as bool? ?? false,
    createdAt: json['created_at']?.toString(),
    contact: json['contact']?.toString(),
    email: json['email']?.toString(),
    contentsCount: (json['contents_count'] as num?)?.toInt(),
    members: (json['members'] as List?)
        ?.map((m) => ProducerMemberModel.fromJson(Map<String, dynamic>.from(m as Map)))
        .toList(),
  );

  final String id;
  final String name;
  final String slug;
  final String? description;
  final String? countryCode;
  final String? logoUrl;
  final bool isVerified;
  final String? createdAt;
  final String? contact;
  final String? email;

  // Champs du détail
  final int? contentsCount;
  final List<ProducerMemberModel>? members;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'slug': slug,
    'description': description,
    'country_code': countryCode,
    'logo_url': logoUrl,
    'is_verified': isVerified,
    'created_at': createdAt,
    'contact': contact,
    'email': email,
  };

  AdminProducerModel copyWith({String? name, String? description, bool? isVerified, String? contact, String? email}) =>
      AdminProducerModel(
        id: id,
        name: name ?? this.name,
        slug: slug,
        description: description ?? this.description,
        countryCode: countryCode,
        logoUrl: logoUrl,
        isVerified: isVerified ?? this.isVerified,
        createdAt: createdAt,
        contact: contact ?? this.contact,
        email: email ?? this.email,
        contentsCount: contentsCount,
        members: members,
      );
}

/// Rôles d'un membre de maison de production.
enum ProducerMemberRole {
  owner,
  manager,
  comptable,
  viewer;

  static ProducerMemberRole fromApi(String? value) =>
      ProducerMemberRole.values.firstWhere((r) => r.name == value, orElse: () => ProducerMemberRole.viewer);
}

class ProducerMemberModel {
  const ProducerMemberModel({required this.id, required this.role, this.isActive = true, this.user});

  factory ProducerMemberModel.fromJson(Map<String, dynamic> json) => ProducerMemberModel(
    id: json['id']?.toString() ?? '',
    role: ProducerMemberRole.fromApi(json['role']?.toString()),
    isActive: json['is_active'] as bool? ?? true,
    user: json['users'] is Map ? Map<String, dynamic>.from(json['users'] as Map) : null,
  );

  final String id;
  final ProducerMemberRole role;
  final bool isActive;
  final Map<String, dynamic>? user;

  String? get userName => user?['full_name']?.toString();
  String get userEmail => user?['email']?.toString() ?? '';

  Map<String, dynamic> toJson() => {'id': id, 'role': role.name, 'is_active': isActive, 'users': user};

  ProducerMemberModel copyWith({ProducerMemberRole? role, bool? isActive}) =>
      ProducerMemberModel(id: id, role: role ?? this.role, isActive: isActive ?? this.isActive, user: user);
}
