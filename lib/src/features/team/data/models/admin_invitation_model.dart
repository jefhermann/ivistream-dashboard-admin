import 'package:ivistream_dashboard_admin/src/features/auth/auth.dart';

/// Invitation envoyée à un futur administrateur.
class AdminInvitationModel {
  const AdminInvitationModel({
    required this.id,
    required this.email,
    required this.role,
    required this.status,
    this.expiresAt,
    this.createdAt,
    this.invitedByName,
  });

  factory AdminInvitationModel.fromJson(Map<String, dynamic> json) {
    final inviter = json['users'] is Map<String, dynamic> ? json['users'] as Map<String, dynamic> : null;
    return AdminInvitationModel(
      id: json['id']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: AdminRole.fromApi(json['role']?.toString()),
      status: json['status']?.toString() ?? 'pending',
      expiresAt: DateTime.tryParse(json['expires_at']?.toString() ?? ''),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      invitedByName: inviter?['full_name']?.toString(),
    );
  }

  final String id;
  final String email;
  final AdminRole role;

  /// pending | accepted | cancelled | expired
  final String status;
  final DateTime? expiresAt;
  final DateTime? createdAt;
  final String? invitedByName;

  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'role': role.apiValue,
    'status': status,
    'expires_at': expiresAt?.toIso8601String(),
    'created_at': createdAt?.toIso8601String(),
  };

  AdminInvitationModel copyWith({String? status}) => AdminInvitationModel(
    id: id,
    email: email,
    role: role,
    status: status ?? this.status,
    expiresAt: expiresAt,
    createdAt: createdAt,
    invitedByName: invitedByName,
  );
}
