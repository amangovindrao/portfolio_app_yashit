import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/permission.dart';
import '../../../../shared/models/enums.dart';
import 'workspace_controller.dart';

/// The current user's role in the active workspace (null when none resolved).
final currentRoleProvider = Provider<WorkspaceRole?>((ref) {
  return ref.watch(activeWorkspaceProvider)?.role;
});

/// The capability set for the active workspace. Defaults to view-only when no
/// workspace/role is resolved, which is the safe (least-privilege) default.
final currentPermissionsProvider = Provider<Set<Permission>>((ref) {
  final role = ref.watch(currentRoleProvider);
  if (role == null) return const {Permission.viewContent};
  return role.permissions;
});

/// Convenience for a single permission check inside widgets/controllers.
final canProvider = Provider.family<bool, Permission>((ref, permission) {
  return ref.watch(currentPermissionsProvider).contains(permission);
});
