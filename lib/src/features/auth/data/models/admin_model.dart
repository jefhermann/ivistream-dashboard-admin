/// Rôles d'administration renvoyés par l'API.
enum AdminRole {
  superAdmin('super_admin'),
  contentManager('content_manager'),
  financeManager('finance_manager'),
  supportAgent('support_agent'),
  analyst('analyst');

  const AdminRole(this.apiValue);

  final String apiValue;

  /// Lecture autorisée par l'API.
  bool get canReadUsers => this == superAdmin || this == supportAgent;
  bool get canReadContents => this == superAdmin || this == contentManager;
  bool get canReadFinance => this == superAdmin || this == financeManager || this == analyst;
  bool get canReadStats => this != supportAgent;

  static AdminRole fromApi(String? value) =>
      AdminRole.values.firstWhere((r) => r.apiValue == value, orElse: () => AdminRole.analyst);
}

/// Administrateur connecté (`/admin/me`).
class AdminModel {
  const AdminModel({required this.id, required this.email, this.fullName, this.role = AdminRole.analyst});

  factory AdminModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] is Map<String, dynamic> ? json['user'] as Map<String, dynamic> : json;
    return AdminModel(
      id: user['id']?.toString() ?? '',
      email: user['email']?.toString() ?? '',
      fullName: user['full_name']?.toString(),
      role: AdminRole.fromApi(user['role']?.toString()),
    );
  }

  final String id;
  final String email;
  final String? fullName;
  final AdminRole role;

  String get displayName => (fullName?.trim().isNotEmpty ?? false) ? fullName!.trim() : email;

  bool get isSuperAdmin => role == AdminRole.superAdmin;

  Map<String, dynamic> toJson() => {'id': id, 'email': email, 'full_name': fullName, 'role': role.apiValue};

  AdminModel copyWith({String? id, String? email, String? fullName, AdminRole? role}) => AdminModel(
    id: id ?? this.id,
    email: email ?? this.email,
    fullName: fullName ?? this.fullName,
    role: role ?? this.role,
  );
}
