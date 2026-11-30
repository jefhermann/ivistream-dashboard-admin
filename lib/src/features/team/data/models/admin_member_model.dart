import 'package:ivistream_dashboard_admin/src/features/auth/auth.dart';

/// Membre de l'équipe d'administration.
class AdminMemberModel {
  const AdminMemberModel({
    required this.id,
    required this.userId,
    required this.email,
    required this.fullName,
    required this.role,
    required this.isActive,
    this.lastLoginAt,
    this.createdAt,
  });

  factory AdminMemberModel.fromJson(Map<String, dynamic> json) {
    final user = json['users'] is Map<String, dynamic> ? json['users'] as Map<String, dynamic> : null;
    return AdminMemberModel(
      id: json['id']?.toString() ?? '',
      userId: user?['id']?.toString() ?? '',
      email: user?['email']?.toString() ?? '',
      fullName: user?['full_name']?.toString() ?? '',
      role: AdminRole.fromApi(json['role']?.toString()),
      isActive: json['is_active'] as bool? ?? true,
      lastLoginAt: DateTime.tryParse(json['last_login_at']?.toString() ?? ''),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
    );
  }

  final String id;
  final String userId;
  final String email;
  final String fullName;
  final AdminRole role;
  final bool isActive;
  final DateTime? lastLoginAt;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'role': role.apiValue,
    'is_active': isActive,
    'last_login_at': lastLoginAt?.toIso8601String(),
    'created_at': createdAt?.toIso8601String(),
    'users': {'id': userId, 'email': email, 'full_name': fullName},
  };

  AdminMemberModel copyWith({AdminRole? role, bool? isActive}) => AdminMemberModel(
    id: id,
    userId: userId,
    email: email,
    fullName: fullName,
    role: role ?? this.role,
    isActive: isActive ?? this.isActive,
    lastLoginAt: lastLoginAt,
    createdAt: createdAt,
  );
}
