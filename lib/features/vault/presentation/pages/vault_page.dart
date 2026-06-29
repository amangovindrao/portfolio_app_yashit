import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../design_system/components/feedback/app_loading.dart';
import '../../../../design_system/components/feedback/app_snackbar.dart';
import '../../../../design_system/components/feedback/empty_state.dart';
import '../../../../design_system/components/glass/glass_container.dart';
import '../../../../design_system/components/layout/responsive_scaffold.dart';
import '../../../../design_system/components/sheets/app_sheet.dart';
import '../../../../design_system/tokens/radii.dart';
import '../../../../design_system/tokens/spacing.dart';
import '../../../../shared/widgets/cms_search_bar.dart';
import '../../domain/entities/vault_file.dart';
import '../../domain/entities/vault_folder.dart';
import '../controllers/vault_browser_controller.dart';
import '../controllers/vault_security_controller.dart';
import '../widgets/file_preview_sheet.dart';

/// The Vault browser — folders + encrypted files with search, favorites, trash,
/// grid/list layout, multi-select bulk delete, upload and folder management.
class VaultPage extends ConsumerWidget {
  const VaultPage({super.key});

  VaultBrowserController _c(WidgetRef ref) =>
      ref.read(vaultBrowserControllerProvider.notifier);

  Future<void> _upload(BuildContext context, WidgetRef ref) async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      withData: true,
    );
    if (result == null) return;
    var uploaded = 0;
    for (final f in result.files) {
      final bytes = f.bytes;
      if (bytes == null) continue;
      final failure = await _c(ref).uploadFile(
        fileName: f.name,
        bytes: bytes,
        mimeType: _mime(f.extension),
      );
      if (failure == null) uploaded++;
    }
    if (context.mounted) {
      AppSnackbar.show(
        context,
        '$uploaded file(s) encrypted & uploaded',
        type: AppMessageType.success,
      );
    }
  }

  Future<void> _newFolder(BuildContext context, WidgetRef ref) async {
    final name = await _promptName(context, title: 'New folder');
    if (name == null || name.isEmpty) return;
    final failure = await _c(ref).createFolder(name);
    if (failure != null && context.mounted) {
      AppSnackbar.show(context, failure.message, type: AppMessageType.error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(vaultBrowserControllerProvider);
    final state = async.valueOrNull;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton.small(
            heroTag: 'vault_new_folder',
            onPressed: () => _newFolder(context, ref),
            child: const Icon(Icons.create_new_folder_rounded),
          ),
          const SizedBox(height: Spacing.sm),
          FloatingActionButton.extended(
            heroTag: 'vault_upload',
            onPressed: () => _upload(context, ref),
            icon: const Icon(Icons.upload_rounded),
            label: const Text('Upload'),
          ),
        ],
      ),
      body: ResponsiveContent(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: Spacing.md),
            Row(
              children: [
                Expanded(
                  child: CmsSearchBar(
                    hint: 'Search files & OCR text…',
                    onChanged: _c(ref).search,
                  ),
                ),
                IconButton(
                  tooltip: 'Toggle layout',
                  onPressed: _c(ref).toggleGrid,
                  icon: Icon(
                    (state?.gridMode ?? true)
                        ? Icons.view_list_rounded
                        : Icons.grid_view_rounded,
                  ),
                ),
                IconButton(
                  tooltip: 'Lock vault',
                  onPressed: () =>
                      ref.read(vaultLockControllerProvider.notifier).lock(),
                  icon: const Icon(Icons.lock_rounded),
                ),
              ],
            ),
            const SizedBox(height: Spacing.sm),
            _ViewChips(
              view: state?.view ?? VaultView.folder,
              onFiles: _c(ref).showRoot,
              onFavorites: _c(ref).showFavorites,
              onTrash: _c(ref).showTrash,
            ),
            if (state != null && state.view == VaultView.folder)
              _Breadcrumb(path: state.path, onTap: _c(ref).navigateTo),
            if (state?.isSelectionMode ?? false)
              _SelectionBar(
                count: state!.selectedFileIds.length,
                onDelete: () => _c(ref).bulkTrash(),
                onClear: _c(ref).clearSelection,
              ),
            const SizedBox(height: Spacing.xs),
            Expanded(
              child: async.when(
                loading: () => const AppLoading(),
                error: (e, _) => EmptyState(
                  icon: Icons.error_outline_rounded,
                  title: 'Could not load Vault',
                  message: '$e',
                  action: FilledButton(
                    onPressed: _c(ref).refresh,
                    child: const Text('Retry'),
                  ),
                ),
                data: (s) => _Body(state: s),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _mime(String? ext) {
    switch ((ext ?? '').toLowerCase()) {
      case 'png':
        return 'image/png';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'gif':
        return 'image/gif';
      case 'pdf':
        return 'application/pdf';
      case 'txt':
        return 'text/plain';
      case 'json':
        return 'application/json';
      case 'csv':
        return 'text/csv';
      case 'mp4':
        return 'video/mp4';
      default:
        return 'application/octet-stream';
    }
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.state});
  final VaultBrowserState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.folders.isEmpty && state.files.isEmpty) {
      return EmptyState(
        icon: state.view == VaultView.trash
            ? Icons.delete_outline_rounded
            : Icons.folder_open_rounded,
        title: switch (state.view) {
          VaultView.trash => 'Trash is empty',
          VaultView.favorites => 'No favorites yet',
          VaultView.search => 'No matches',
          VaultView.folder => 'This folder is empty',
        },
        message: state.view == VaultView.folder
            ? 'Upload files or create a folder to get started.'
            : null,
      );
    }

    final controller = ref.read(vaultBrowserControllerProvider.notifier);

    Future<void> openFile(VaultFile f) =>
        AppSheet.show<void>(context, builder: (_) => FilePreviewSheet(file: f));

    Future<void> fileMenu(VaultFile f) async {
      final action = await showModalBottomSheet<String>(
        context: context,
        builder: (_) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(
                  f.isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                ),
                title: Text(f.isFavorite ? 'Unfavorite' : 'Favorite'),
                onTap: () => Navigator.pop(context, 'fav'),
              ),
              if (!f.isTrashed)
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded),
                  title: const Text('Move to trash'),
                  onTap: () => Navigator.pop(context, 'trash'),
                )
              else ...[
                ListTile(
                  leading: const Icon(Icons.restore_rounded),
                  title: const Text('Restore'),
                  onTap: () => Navigator.pop(context, 'restore'),
                ),
                ListTile(
                  leading: const Icon(Icons.delete_forever_rounded),
                  title: const Text('Delete permanently'),
                  onTap: () => Navigator.pop(context, 'purge'),
                ),
              ],
            ],
          ),
        ),
      );
      switch (action) {
        case 'fav':
          await controller.toggleFavorite(f);
        case 'trash':
          await controller.trash(f.id);
        case 'restore':
          await controller.restore(f.id);
        case 'purge':
          await controller.secureDelete(f);
      }
    }

    if (state.gridMode) {
      final crossAxisCount = context.responsive<int>(
        phone: 2,
        tablet: 4,
        desktop: 6,
      );
      return GridView.count(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: Spacing.md,
        crossAxisSpacing: Spacing.md,
        padding: const EdgeInsets.only(bottom: Spacing.huge),
        children: [
          for (final folder in state.folders)
            _FolderTile(
              folder: folder,
              onOpen: () => controller.openFolder(folder),
            ),
          for (final file in state.files)
            _FileGridTile(
              file: file,
              selected: state.selectedFileIds.contains(file.id),
              onTap: () => state.isSelectionMode
                  ? controller.toggleSelect(file.id)
                  : openFile(file),
              onLongPress: () => controller.toggleSelect(file.id),
              onMenu: () => fileMenu(file),
            ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: Spacing.huge),
      children: [
        for (final folder in state.folders)
          ListTile(
            leading: const Icon(Icons.folder_rounded),
            title: Text(folder.name),
            onTap: () => controller.openFolder(folder),
          ),
        for (final file in state.files)
          ListTile(
            leading: Icon(_iconFor(file.kind)),
            title: Text(file.name),
            subtitle: Text(
              '${file.readableSize} · ${file.extension.toUpperCase()}',
            ),
            trailing: IconButton(
              icon: const Icon(Icons.more_vert_rounded),
              onPressed: () => fileMenu(file),
            ),
            onTap: () => openFile(file),
            onLongPress: () => controller.toggleSelect(file.id),
          ),
      ],
    );
  }
}

class _FolderTile extends StatelessWidget {
  const _FolderTile({required this.folder, required this.onOpen});
  final VaultFolder folder;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onOpen,
        borderRadius: Radii.glassCard,
        child: Padding(
          padding: const EdgeInsets.all(Spacing.md),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.folder_rounded,
                size: 40,
                color: context.colors.primary,
              ),
              const SizedBox(height: Spacing.sm),
              Text(
                folder.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.labelLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FileGridTile extends StatelessWidget {
  const _FileGridTile({
    required this.file,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
    required this.onMenu,
  });

  final VaultFile file;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: EdgeInsets.zero,
      tint: selected ? context.colors.primary.withValues(alpha: 0.18) : null,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: Radii.glassCard,
        child: Padding(
          padding: const EdgeInsets.all(Spacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: InkWell(
                  onTap: onMenu,
                  child: Icon(
                    Icons.more_horiz_rounded,
                    size: 18,
                    color: context.colors.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
              Icon(
                _iconFor(file.kind),
                size: 34,
                color: context.colors.primary,
              ),
              const SizedBox(height: Spacing.xs),
              Text(
                file.name,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.labelMedium,
              ),
              if (file.isFavorite)
                const Icon(Icons.star_rounded, size: 12, color: Colors.amber),
            ],
          ),
        ),
      ),
    );
  }
}

class _ViewChips extends StatelessWidget {
  const _ViewChips({
    required this.view,
    required this.onFiles,
    required this.onFavorites,
    required this.onTrash,
  });

  final VaultView view;
  final VoidCallback onFiles;
  final VoidCallback onFavorites;
  final VoidCallback onTrash;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ChoiceChip(
          label: const Text('Files'),
          selected: view == VaultView.folder || view == VaultView.search,
          onSelected: (_) => onFiles(),
        ),
        const SizedBox(width: Spacing.xs),
        ChoiceChip(
          label: const Text('Favorites'),
          selected: view == VaultView.favorites,
          onSelected: (_) => onFavorites(),
        ),
        const SizedBox(width: Spacing.xs),
        ChoiceChip(
          label: const Text('Trash'),
          selected: view == VaultView.trash,
          onSelected: (_) => onTrash(),
        ),
      ],
    );
  }
}

class _Breadcrumb extends StatelessWidget {
  const _Breadcrumb({required this.path, required this.onTap});
  final List<VaultFolder> path;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          TextButton(onPressed: () => onTap(-1), child: const Text('Vault')),
          for (var i = 0; i < path.length; i++) ...[
            const Icon(Icons.chevron_right_rounded, size: 18),
            TextButton(onPressed: () => onTap(i), child: Text(path[i].name)),
          ],
        ],
      ),
    );
  }
}

class _SelectionBar extends StatelessWidget {
  const _SelectionBar({
    required this.count,
    required this.onDelete,
    required this.onClear,
  });
  final int count;
  final VoidCallback onDelete;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
      child: Row(
        children: [
          Text('$count selected', style: context.textStyles.labelLarge),
          const Spacer(),
          IconButton(
            tooltip: 'Move to trash',
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          IconButton(
            tooltip: 'Clear',
            onPressed: onClear,
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }
}

IconData _iconFor(VaultFileKind kind) => switch (kind) {
  VaultFileKind.image => Icons.image_rounded,
  VaultFileKind.video => Icons.movie_rounded,
  VaultFileKind.audio => Icons.audiotrack_rounded,
  VaultFileKind.pdf => Icons.picture_as_pdf_rounded,
  VaultFileKind.document => Icons.description_rounded,
  VaultFileKind.spreadsheet => Icons.table_chart_rounded,
  VaultFileKind.presentation => Icons.slideshow_rounded,
  VaultFileKind.archive => Icons.folder_zip_rounded,
  VaultFileKind.code => Icons.code_rounded,
  VaultFileKind.text => Icons.notes_rounded,
  VaultFileKind.other => Icons.insert_drive_file_rounded,
};

Future<String?> _promptName(BuildContext context, {required String title}) {
  final controller = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        decoration: const InputDecoration(hintText: 'Name'),
        onSubmitted: (v) => Navigator.pop(context, v.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, controller.text.trim()),
          child: const Text('Create'),
        ),
      ],
    ),
  );
}
