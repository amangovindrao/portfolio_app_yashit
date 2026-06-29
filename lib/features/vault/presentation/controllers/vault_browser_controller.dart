import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../core/error/failures.dart';
import '../../../workspace/presentation/controllers/workspace_controller.dart';
import '../../data/repositories/vault_repository.dart';
import '../../domain/entities/vault_file.dart';
import '../../domain/entities/vault_folder.dart';
import 'vault_security_controller.dart';

/// Which collection the browser is currently showing.
enum VaultView { folder, favorites, trash, search }

/// Immutable browser state: the folders/files in view, the navigation path
/// (breadcrumb), the active view/filter, search term, selection and layout.
class VaultBrowserState {
  const VaultBrowserState({
    this.folders = const [],
    this.files = const [],
    this.path = const [],
    this.view = VaultView.folder,
    this.search = '',
    this.selectedFileIds = const {},
    this.gridMode = true,
  });

  final List<VaultFolder> folders;
  final List<VaultFile> files;
  final List<VaultFolder> path; // empty == root
  final VaultView view;
  final String search;
  final Set<String> selectedFileIds;
  final bool gridMode;

  String? get currentFolderId => path.isEmpty ? null : path.last.id;
  bool get isSelectionMode => selectedFileIds.isNotEmpty;

  VaultBrowserState copyWith({
    List<VaultFolder>? folders,
    List<VaultFile>? files,
    List<VaultFolder>? path,
    VaultView? view,
    String? search,
    Set<String>? selectedFileIds,
    bool? gridMode,
  }) {
    return VaultBrowserState(
      folders: folders ?? this.folders,
      files: files ?? this.files,
      path: path ?? this.path,
      view: view ?? this.view,
      search: search ?? this.search,
      selectedFileIds: selectedFileIds ?? this.selectedFileIds,
      gridMode: gridMode ?? this.gridMode,
    );
  }
}

class VaultBrowserController extends AsyncNotifier<VaultBrowserState> {
  String? _ws;

  VaultRepository get _repo => ref.read(vaultRepositoryProvider);
  String? get _uid => ref.read(supabaseServiceProvider).currentUser?.id;

  @override
  Future<VaultBrowserState> build() async {
    _ws = ref.watch(activeWorkspaceIdProvider);
    if (_ws == null) return const VaultBrowserState();
    return _loadFolder(const VaultBrowserState());
  }

  Future<VaultBrowserState> _loadFolder(VaultBrowserState base) async {
    final ws = _ws!;
    final folders = await _repo.listFolders(ws, base.currentFolderId);
    final files = await _repo.listFiles(ws, folderId: base.currentFolderId);
    return base.copyWith(
      view: VaultView.folder,
      folders: folders.valueOrNull ?? const [],
      files: files.valueOrNull ?? const [],
      search: '',
    );
  }

  Future<void> _reload() async {
    final current = state.valueOrNull ?? const VaultBrowserState();
    state = const AsyncValue<VaultBrowserState>.loading().copyWithPrevious(
      state,
    );
    state = await AsyncValue.guard(() async {
      switch (current.view) {
        case VaultView.folder:
          return _loadFolder(current);
        case VaultView.favorites:
          final files = await _repo.listFiles(_ws!, favoritesOnly: true);
          return current.copyWith(
            folders: const [],
            files: files.valueOrNull ?? const [],
          );
        case VaultView.trash:
          final files = await _repo.listFiles(_ws!, trashed: true);
          return current.copyWith(
            folders: const [],
            files: files.valueOrNull ?? const [],
          );
        case VaultView.search:
          final files = await _repo.listFiles(_ws!, search: current.search);
          return current.copyWith(
            folders: const [],
            files: files.valueOrNull ?? const [],
          );
      }
    });
  }

  // ── Navigation ─────────────────────────────────────────────────────────--
  Future<void> openFolder(VaultFolder folder) async {
    final current = state.valueOrNull ?? const VaultBrowserState();
    final next = current.copyWith(
      path: [...current.path, folder],
      view: VaultView.folder,
      selectedFileIds: const {},
    );
    state = AsyncValue.data(next);
    state = await AsyncValue.guard(() => _loadFolder(next));
  }

  /// Navigate to a breadcrumb index; -1 returns to root.
  Future<void> navigateTo(int index) async {
    final current = state.valueOrNull ?? const VaultBrowserState();
    final path = index < 0
        ? <VaultFolder>[]
        : current.path.sublist(0, index + 1);
    final next = current.copyWith(
      path: path,
      view: VaultView.folder,
      selectedFileIds: const {},
    );
    state = AsyncValue.data(next);
    state = await AsyncValue.guard(() => _loadFolder(next));
  }

  Future<void> showFavorites() async {
    state = AsyncValue.data(
      (state.valueOrNull ?? const VaultBrowserState()).copyWith(
        view: VaultView.favorites,
        selectedFileIds: const {},
      ),
    );
    await _reload();
  }

  Future<void> showTrash() async {
    state = AsyncValue.data(
      (state.valueOrNull ?? const VaultBrowserState()).copyWith(
        view: VaultView.trash,
        selectedFileIds: const {},
      ),
    );
    await _reload();
  }

  Future<void> showRoot() => navigateTo(-1);

  Future<void> search(String term) async {
    final current = state.valueOrNull ?? const VaultBrowserState();
    if (term.trim().isEmpty) {
      await navigateTo(current.path.length - 1);
      return;
    }
    state = AsyncValue.data(
      current.copyWith(view: VaultView.search, search: term.trim()),
    );
    await _reload();
  }

  void toggleGrid() {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncValue.data(current.copyWith(gridMode: !current.gridMode));
  }

  Future<void> refresh() => _reload();

  // ── Selection ──────────────────────────────────────────────────────────--
  void toggleSelect(String fileId) {
    final current = state.valueOrNull;
    if (current == null) return;
    final next = Set<String>.from(current.selectedFileIds);
    next.contains(fileId) ? next.remove(fileId) : next.add(fileId);
    state = AsyncValue.data(current.copyWith(selectedFileIds: next));
  }

  void clearSelection() {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncValue.data(current.copyWith(selectedFileIds: const {}));
  }

  // ── Folder ops ─────────────────────────────────────────────────────────--
  Future<Failure?> createFolder(String name) async {
    final current = state.valueOrNull ?? const VaultBrowserState();
    final folder = VaultFolder.create(
      workspaceId: _ws!,
      name: name,
      parentId: current.currentFolderId,
    );
    return _after(_repo.createFolder(folder, createdBy: _uid));
  }

  Future<Failure?> renameFolder(String id, String name) =>
      _after(_repo.renameFolder(_ws!, id, name));

  Future<Failure?> deleteFolder(String id) =>
      _after(_repo.deleteFolder(_ws!, id));

  // ── File ops ───────────────────────────────────────────────────────────--
  Future<Failure?> uploadFile({
    required String fileName,
    required Uint8List bytes,
    String mimeType = 'application/octet-stream',
    String? docCategory,
    List<String> tags = const [],
  }) async {
    final current = state.valueOrNull ?? const VaultBrowserState();
    return _after(
      _repo.uploadFile(
        workspaceId: _ws!,
        fileName: fileName,
        bytes: bytes,
        folderId: current.currentFolderId,
        mimeType: mimeType,
        docCategory: docCategory,
        tags: tags,
        createdBy: _uid,
      ),
    );
  }

  Future<Failure?> toggleFavorite(VaultFile f) =>
      _after(_repo.setFavorite(_ws!, f.id, favorite: !f.isFavorite));

  Future<Failure?> rename(String id, String name) =>
      _after(_repo.rename(_ws!, id, name));

  Future<Failure?> move(String id, String? folderId) =>
      _after(_repo.move(_ws!, id, folderId));

  Future<Failure?> trash(String id) => _after(_repo.softDelete(_ws!, id));

  Future<Failure?> restore(String id) => _after(_repo.restore(_ws!, id));

  Future<Failure?> secureDelete(VaultFile f) => _after(_repo.secureDelete(f));

  Future<Failure?> bulkTrash() async {
    final current = state.valueOrNull;
    if (current == null) return null;
    for (final id in current.selectedFileIds) {
      await _repo.softDelete(_ws!, id);
    }
    clearSelection();
    await _reload();
    return null;
  }

  Future<Uint8List?> decrypt(VaultFile f) async =>
      (await _repo.downloadBytes(f)).valueOrNull;

  Future<Failure?> _after(Future<dynamic> future) async {
    final result = await future;
    final failure = (result as dynamic).failureOrNull as Failure?;
    if (failure == null) await _reload();
    return failure;
  }
}

final vaultBrowserControllerProvider =
    AsyncNotifierProvider<VaultBrowserController, VaultBrowserState>(
      VaultBrowserController.new,
    );
