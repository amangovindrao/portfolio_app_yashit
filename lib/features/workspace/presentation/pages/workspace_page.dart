import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/permission.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../design_system/components/dialogs/confirm_dialog.dart';
import '../../../../design_system/components/feedback/app_loading.dart';
import '../../../../design_system/components/feedback/app_snackbar.dart';
import '../../../../design_system/components/feedback/empty_state.dart';
import '../../../../design_system/components/glass/glass_container.dart';
import '../../../../design_system/components/layout/responsive_scaffold.dart';
import '../../../../design_system/tokens/radii.dart';
import '../../../../design_system/tokens/spacing.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/widgets/permission_guard.dart';
import '../../domain/entities/workspace_member.dart';
import '../controllers/members_controller.dart';
import '../controllers/permission_controller.dart';
import '../controllers/workspace_controller.dart';

/// Workspace management: identity, members with avatars/roles, invite, role
/// changes, removal and ownership transfer — all gated by [Permission].
class WorkspacePage extends ConsumerWidget {
  const WorkspacePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workspace = ref.watch(activeWorkspaceProvider);
    final membersAsync = ref.watch(membersControllerProvider);
    final canManage = ref.watch(canProvider(Permission.manageMembers));

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: () => _invite(context, ref),
              icon: const Icon(Icons.person_add_rounded),
              label: const Text('Invite'),
            )
          : null,
      body: ResponsiveContent(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: Spacing.lg),
          children: [
            if (workspace != null)
              GlassContainer(
                padding: const EdgeInsets.all(Spacing.lg),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: context.colors.primary.withValues(
                        alpha: 0.15,
                      ),
                      child: Text(
                        workspace.name.isNotEmpty
                            ? workspace.name[0].toUpperCase()
                            : 'W',
                        style: context.textStyles.titleLarge,
                      ),
                    ),
                    const SizedBox(width: Spacing.md),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          workspace.name,
                          style: context.textStyles.titleLarge,
                        ),
                        Text(
                          'Plan: ${workspace.plan} · Your role: '
                          '${workspace.role.label}',
                          style: context.textStyles.bodySmall?.copyWith(
                            color: context.colors.onSurface.withValues(
                              alpha: 0.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            const SizedBox(height: Spacing.lg),
            Text('Members', style: context.textStyles.titleMedium),
            const SizedBox(height: Spacing.sm),
            membersAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(Spacing.xl),
                child: AppLoading(),
              ),
              error: (e, _) => EmptyState(
                icon: Icons.group_off_rounded,
                title: 'Could not load members',
                message: '$e',
              ),
              data: (members) => Column(
                children: [
                  for (final m in members)
                    _MemberTile(member: m, canManage: canManage),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _invite(BuildContext context, WidgetRef ref) async {
    final emailController = TextEditingController();
    var role = WorkspaceRole.viewer;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Invite member'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: emailController,
                autofocus: true,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: Spacing.md),
              DropdownButtonFormField<WorkspaceRole>(
                value: role,
                decoration: const InputDecoration(labelText: 'Role'),
                items: WorkspaceRole.values
                    .where((r) => r != WorkspaceRole.owner)
                    .map(
                      (r) => DropdownMenuItem(value: r, child: Text(r.label)),
                    )
                    .toList(),
                onChanged: (v) => setState(() => role = v ?? role),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Send invite'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) return;
    final failure = await ref
        .read(membersControllerProvider.notifier)
        .invite(emailController.text.trim(), role);
    if (!context.mounted) return;
    AppSnackbar.show(
      context,
      failure?.message ?? 'Member added',
      type: failure == null ? AppMessageType.success : AppMessageType.error,
    );
  }
}

class _MemberTile extends ConsumerWidget {
  const _MemberTile({required this.member, required this.canManage});

  final WorkspaceMember member;
  final bool canManage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(membersControllerProvider.notifier);
    final isOwner = member.role == WorkspaceRole.owner;

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.sm),
      child: GlassContainer(
        padding: const EdgeInsets.all(Spacing.sm),
        child: Row(
          children: [
            CircleAvatar(
              backgroundImage: member.avatarUrl != null
                  ? NetworkImage(member.avatarUrl!)
                  : null,
              child: member.avatarUrl == null ? Text(member.initials) : null,
            ),
            const SizedBox(width: Spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.displayName.isEmpty
                        ? member.email
                        : member.displayName,
                    style: context.textStyles.titleSmall,
                  ),
                  Text(
                    member.email,
                    style: context.textStyles.labelSmall?.copyWith(
                      color: context.colors.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            if (canManage && !isOwner)
              _RoleDropdown(
                role: member.role,
                onChanged: (r) => controller.changeRole(member.id, r),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.sm,
                  vertical: Spacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: context.colors.primary.withValues(alpha: 0.1),
                  borderRadius: Radii.all(Radii.pill),
                ),
                child: Text(
                  member.role.label,
                  style: context.textStyles.labelSmall,
                ),
              ),
            PermissionGuard(
              permission: Permission.manageMembers,
              child: isOwner
                  ? const SizedBox.shrink()
                  : PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert_rounded),
                      onSelected: (v) async {
                        if (v == 'remove') {
                          final ok = await ConfirmDialog.show(
                            context,
                            title: 'Remove member?',
                            message:
                                'Remove ${member.email} from this workspace.',
                            destructive: true,
                            confirmLabel: 'Remove',
                          );
                          if (ok) await controller.remove(member.id);
                        } else if (v == 'transfer') {
                          final ok = await ConfirmDialog.show(
                            context,
                            title: 'Transfer ownership?',
                            message:
                                'Make ${member.email} the owner. You will '
                                'become an admin. This cannot be undone.',
                            destructive: true,
                            confirmLabel: 'Transfer',
                          );
                          if (ok) {
                            await controller.transferOwnership(member.userId);
                          }
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'transfer',
                          child: Text('Transfer ownership'),
                        ),
                        const PopupMenuItem(
                          value: 'remove',
                          child: Text('Remove'),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleDropdown extends StatelessWidget {
  const _RoleDropdown({required this.role, required this.onChanged});

  final WorkspaceRole role;
  final ValueChanged<WorkspaceRole> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButton<WorkspaceRole>(
      value: role,
      underline: const SizedBox.shrink(),
      items: WorkspaceRole.values
          .where((r) => r != WorkspaceRole.owner)
          .map((r) => DropdownMenuItem(value: r, child: Text(r.label)))
          .toList(),
      onChanged: (v) => v == null ? null : onChanged(v),
    );
  }
}
