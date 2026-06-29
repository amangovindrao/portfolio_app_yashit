import '../../shared/models/enums.dart';

/// Fine-grained capabilities used for authorization across the whole platform.
///
/// Modules check a [Permission] (not a role) so the role→permission mapping can
/// evolve — and custom roles can be added later — without touching call sites.
enum Permission {
  viewContent,
  createContent,
  editContent,
  deleteContent,
  publishContent,
  manageVault,
  viewAnalytics,
  manageMembers,
  manageRoles,
  manageThemes,
  manageWorkspaceSettings,
  manageBilling,
  transferOwnership,
  deleteWorkspace,
}

/// The single source of truth mapping a [WorkspaceRole] to its capabilities.
///
/// This is intentionally data (a map) rather than scattered `if (role == …)`
/// checks, so it is auditable, testable and extensible toward custom roles.
abstract final class RbacPolicy {
  RbacPolicy._();

  static const Set<Permission> _all = {...Permission.values};

  static final Map<WorkspaceRole, Set<Permission>> _matrix = {
    WorkspaceRole.owner: _all,
    WorkspaceRole.superAdmin: _all.difference({
      Permission.transferOwnership,
      Permission.deleteWorkspace,
    }),
    WorkspaceRole.admin: {
      Permission.viewContent,
      Permission.createContent,
      Permission.editContent,
      Permission.deleteContent,
      Permission.publishContent,
      Permission.manageVault,
      Permission.viewAnalytics,
      Permission.manageMembers,
      Permission.manageThemes,
      Permission.manageWorkspaceSettings,
    },
    WorkspaceRole.manager: {
      Permission.viewContent,
      Permission.createContent,
      Permission.editContent,
      Permission.deleteContent,
      Permission.publishContent,
      Permission.manageVault,
      Permission.viewAnalytics,
    },
    WorkspaceRole.editor: {
      Permission.viewContent,
      Permission.createContent,
      Permission.editContent,
      Permission.publishContent,
      Permission.manageVault,
    },
    WorkspaceRole.contentWriter: {
      Permission.viewContent,
      Permission.createContent,
      Permission.editContent,
    },
    WorkspaceRole.viewer: {Permission.viewContent, Permission.viewAnalytics},
    WorkspaceRole.guest: {Permission.viewContent},
  };

  static Set<Permission> permissionsFor(WorkspaceRole role) =>
      _matrix[role] ?? const {Permission.viewContent};

  static bool can(WorkspaceRole role, Permission permission) =>
      permissionsFor(role).contains(permission);
}

extension WorkspaceRolePermissions on WorkspaceRole {
  Set<Permission> get permissions => RbacPolicy.permissionsFor(this);
  bool can(Permission permission) => RbacPolicy.can(this, permission);
}
