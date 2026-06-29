import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../app/providers/theme_provider.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../data/repositories/workspace_repository.dart';
import '../../domain/entities/workspace.dart';

final workspaceRepositoryProvider = Provider<WorkspaceRepository>(
  (ref) => WorkspaceRepository(ref.watch(supabaseServiceProvider)),
);

/// Loads the current user's workspaces. Refreshes when auth state changes.
final workspacesProvider = FutureProvider<List<Workspace>>((ref) async {
  ref.watch(currentUserIdProvider);
  final result = await ref.watch(workspaceRepositoryProvider).myWorkspaces();
  return result.fold((failure) => throw failure, (list) => list);
});

/// Holds the id of the active workspace, persisted across launches. Defaults to
/// the first workspace the user belongs to.
class ActiveWorkspaceController extends Notifier<String?> {
  @override
  String? build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final stored = prefs.getString(StorageKeys.activeWorkspaceId);

    final workspaces = ref.watch(workspacesProvider).valueOrNull;
    if (workspaces == null || workspaces.isEmpty) return stored;

    final exists = workspaces.any((w) => w.id == stored);
    return exists ? stored : workspaces.first.id;
  }

  Future<void> select(String workspaceId) async {
    state = workspaceId;
    await ref
        .read(sharedPreferencesProvider)
        .setString(StorageKeys.activeWorkspaceId, workspaceId);
  }
}

final activeWorkspaceIdProvider =
    NotifierProvider<ActiveWorkspaceController, String?>(
      ActiveWorkspaceController.new,
    );

/// The resolved active [Workspace] object (or null while loading / signed out).
final activeWorkspaceProvider = Provider<Workspace?>((ref) {
  final id = ref.watch(activeWorkspaceIdProvider);
  final workspaces = ref.watch(workspacesProvider).valueOrNull;
  if (id == null || workspaces == null) return null;
  for (final w in workspaces) {
    if (w.id == id) return w;
  }
  return workspaces.isNotEmpty ? workspaces.first : null;
});
