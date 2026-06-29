import '../../../../core/constants/db_tables.dart';
import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../infrastructure/supabase/supabase_service.dart';
import '../../../../shared/models/enums.dart';
import '../../domain/entities/workspace.dart';
import '../../domain/entities/workspace_member.dart';

/// Loads the workspaces the current user belongs to (with their role). Tenant
/// isolation is enforced by RLS; this simply reads the membership join.
class WorkspaceRepository {
  WorkspaceRepository(this._supa);

  final SupabaseService _supa;

  Future<Result<List<Workspace>>> myWorkspaces() async {
    try {
      final uid = _supa.currentUser?.id;
      if (uid == null) return const Result.success(<Workspace>[]);

      final rows = await _supa.client
          .from(DbTables.workspaceMembers)
          .select('role, workspaces(*)')
          .eq('user_id', uid);

      final list = <Workspace>[];
      for (final row in rows.cast<Map<String, dynamic>>()) {
        final ws = row['workspaces'];
        if (ws is Map<String, dynamic>) {
          list.add(
            Workspace.fromMap(
              ws,
              role: WorkspaceRole.fromString(row['role'] as String?),
            ),
          );
        }
      }
      list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return Result.success(list);
    } on Object catch (e, s) {
      return Result.failure(ErrorMapper.map(e, s));
    }
  }

  /// All members of [workspaceId] with their identity + profile, newest last.
  Future<Result<List<WorkspaceMember>>> members(String workspaceId) async {
    try {
      final rows = await _supa.client
          .from(DbTables.workspaceMembers)
          .select('id, role, user_id, created_at, users(email)')
          .eq('workspace_id', workspaceId);

      final memberRows = rows.cast<Map<String, dynamic>>();
      final userIds = memberRows
          .map((r) => r['user_id'] as String)
          .toList(growable: false);

      // Fetch profiles in one round-trip and index by user_id.
      final profiles = <String, Map<String, dynamic>>{};
      if (userIds.isNotEmpty) {
        final pRows = await _supa.client
            .from(DbTables.profiles)
            .select('user_id, display_name, avatar_url')
            .inFilter('user_id', userIds);
        for (final p in pRows.cast<Map<String, dynamic>>()) {
          profiles[p['user_id'] as String] = p;
        }
      }

      final members = memberRows.map((r) {
        final userId = r['user_id'] as String;
        final user = (r['users'] as Map?)?.cast<String, dynamic>();
        final profile = profiles[userId];
        return WorkspaceMember(
          id: r['id'] as String,
          userId: userId,
          role: WorkspaceRole.fromString(r['role'] as String?),
          email: user?['email'] as String? ?? '',
          displayName: profile?['display_name'] as String? ?? '',
          avatarUrl: profile?['avatar_url'] as String?,
          joinedAt:
              DateTime.tryParse(r['created_at'] as String? ?? '') ??
              DateTime.now(),
        );
      }).toList()..sort((a, b) => a.role.index.compareTo(b.role.index));

      return Result.success(members);
    } on Object catch (e, s) {
      return Result.failure(ErrorMapper.map(e, s));
    }
  }

  /// Invites an existing user (by email) into the workspace with [role].
  /// Returns a friendly failure if no account exists for that email yet.
  Future<Result<void>> inviteByEmail(
    String workspaceId,
    String email,
    WorkspaceRole role,
  ) async {
    try {
      final user = await _supa.client
          .from(DbTables.users)
          .select('id')
          .eq('email', email.trim())
          .maybeSingle();
      if (user == null) {
        return const Result.failure(
          ValidationFailure(
            message: 'No PortfolioOS account exists for that email yet.',
            code: 'members/no-user',
          ),
        );
      }
      await _supa.client.from(DbTables.workspaceMembers).upsert({
        'workspace_id': workspaceId,
        'user_id': user['id'],
        'role': role.wireName,
        'invited_by': _supa.currentUser?.id,
      }, onConflict: 'workspace_id,user_id');
      return const Result.success(null);
    } on Object catch (e, s) {
      return Result.failure(ErrorMapper.map(e, s));
    }
  }

  Future<Result<void>> changeRole(
    String workspaceId,
    String memberId,
    WorkspaceRole role,
  ) async {
    try {
      await _supa.client
          .from(DbTables.workspaceMembers)
          .update({'role': role.wireName})
          .eq('workspace_id', workspaceId)
          .eq('id', memberId);
      return const Result.success(null);
    } on Object catch (e, s) {
      return Result.failure(ErrorMapper.map(e, s));
    }
  }

  Future<Result<void>> removeMember(String workspaceId, String memberId) async {
    try {
      await _supa.client
          .from(DbTables.workspaceMembers)
          .delete()
          .eq('workspace_id', workspaceId)
          .eq('id', memberId);
      return const Result.success(null);
    } on Object catch (e, s) {
      return Result.failure(ErrorMapper.map(e, s));
    }
  }

  /// Transfers ownership: promotes [newOwnerUserId] to owner, demotes the
  /// previous owner to admin and updates the workspace's owner_id.
  Future<Result<void>> transferOwnership(
    String workspaceId,
    String newOwnerUserId,
  ) async {
    try {
      final previousOwner = _supa.currentUser?.id;
      await _supa.client
          .from(DbTables.workspaceMembers)
          .update({'role': WorkspaceRole.owner.wireName})
          .eq('workspace_id', workspaceId)
          .eq('user_id', newOwnerUserId);
      if (previousOwner != null) {
        await _supa.client
            .from(DbTables.workspaceMembers)
            .update({'role': WorkspaceRole.admin.wireName})
            .eq('workspace_id', workspaceId)
            .eq('user_id', previousOwner);
      }
      await _supa.client
          .from(DbTables.workspaces)
          .update({'owner_id': newOwnerUserId})
          .eq('id', workspaceId);
      return const Result.success(null);
    } on Object catch (e, s) {
      return Result.failure(ErrorMapper.map(e, s));
    }
  }
}
