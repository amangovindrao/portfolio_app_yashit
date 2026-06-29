import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failures.dart';
import '../../../../shared/models/enums.dart';
import '../../domain/entities/workspace_member.dart';
import 'workspace_controller.dart';

/// Loads and mutates the active workspace's membership. All operations are
/// additionally enforced server-side by RLS (only admins+ can write members).
class MembersController extends AsyncNotifier<List<WorkspaceMember>> {
  String? _ws;

  @override
  Future<List<WorkspaceMember>> build() async {
    _ws = ref.watch(activeWorkspaceIdProvider);
    if (_ws == null) return const [];
    final result = await ref.read(workspaceRepositoryProvider).members(_ws!);
    return result.fold((failure) => throw failure, (list) => list);
  }

  Future<void> _reload() async {
    if (_ws == null) return;
    state = const AsyncValue<List<WorkspaceMember>>.loading().copyWithPrevious(
      state,
    );
    state = await AsyncValue.guard(() async {
      final result = await ref.read(workspaceRepositoryProvider).members(_ws!);
      return result.fold((failure) => throw failure, (list) => list);
    });
  }

  Future<Failure?> invite(String email, WorkspaceRole role) => _run(
    () =>
        ref.read(workspaceRepositoryProvider).inviteByEmail(_ws!, email, role),
  );

  Future<Failure?> changeRole(String memberId, WorkspaceRole role) => _run(
    () =>
        ref.read(workspaceRepositoryProvider).changeRole(_ws!, memberId, role),
  );

  Future<Failure?> remove(String memberId) => _run(
    () => ref.read(workspaceRepositoryProvider).removeMember(_ws!, memberId),
  );

  Future<Failure?> transferOwnership(String userId) async {
    final failure = await _run(
      () =>
          ref.read(workspaceRepositoryProvider).transferOwnership(_ws!, userId),
    );
    if (failure == null) ref.invalidate(workspacesProvider);
    return failure;
  }

  Future<Failure?> _run(Future<dynamic> Function() op) async {
    if (_ws == null) {
      return const UnknownFailure(message: 'No active workspace.');
    }
    final result = await op();
    final failure = (result as dynamic).failureOrNull as Failure?;
    if (failure == null) await _reload();
    return failure;
  }
}

final membersControllerProvider =
    AsyncNotifierProvider<MembersController, List<WorkspaceMember>>(
      MembersController.new,
    );
