import '../../../../shared/models/enums.dart';

/// A tenant. Everything in PortfolioOS lives inside a workspace. The current
/// user's [role] (resolved from `workspace_members`) drives RBAC in the UI.
class Workspace {
  const Workspace({
    required this.id,
    required this.name,
    required this.slug,
    required this.ownerId,
    required this.plan,
    required this.role,
    required this.createdAt,
  });

  factory Workspace.fromMap(Map<String, dynamic> map, {WorkspaceRole? role}) {
    return Workspace(
      id: map['id'] as String,
      name: map['name'] as String? ?? 'Workspace',
      slug: map['slug'] as String? ?? '',
      ownerId: map['owner_id'] as String? ?? '',
      plan: map['plan'] as String? ?? 'free',
      role: role ?? WorkspaceRole.fromString(map['role'] as String?),
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  final String id;
  final String name;
  final String slug;
  final String ownerId;
  final String plan;
  final WorkspaceRole role;
  final DateTime createdAt;

  bool get canEdit => role.canEdit;
}
