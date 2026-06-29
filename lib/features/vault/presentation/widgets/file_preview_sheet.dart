import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../../design_system/components/dialogs/confirm_dialog.dart';
import '../../../../design_system/components/feedback/app_loading.dart';
import '../../../../design_system/components/feedback/app_snackbar.dart';
import '../../../../design_system/tokens/radii.dart';
import '../../../../design_system/tokens/spacing.dart';
import '../../domain/entities/vault_file.dart';
import '../controllers/vault_browser_controller.dart';

/// Decrypts a Vault file in memory and previews it (image / text / metadata),
/// with favorite, share (decrypted) and secure-delete actions.
class FilePreviewSheet extends ConsumerStatefulWidget {
  const FilePreviewSheet({required this.file, super.key});

  final VaultFile file;

  @override
  ConsumerState<FilePreviewSheet> createState() => _FilePreviewSheetState();
}

class _FilePreviewSheetState extends ConsumerState<FilePreviewSheet> {
  Uint8List? _bytes;
  Object? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _decrypt();
  }

  Future<void> _decrypt() async {
    final bytes = await ref
        .read(vaultBrowserControllerProvider.notifier)
        .decrypt(widget.file);
    if (!mounted) return;
    setState(() {
      _bytes = bytes;
      _error = bytes == null ? 'Could not decrypt file' : null;
      _loading = false;
    });
  }

  Future<void> _share() async {
    final bytes = _bytes;
    if (bytes == null) return;
    await Share.shareXFiles([
      XFile.fromData(
        bytes,
        name: widget.file.originalName.isEmpty
            ? widget.file.name
            : widget.file.originalName,
        mimeType: widget.file.mimeType,
      ),
    ]);
  }

  Future<void> _delete() async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Securely delete?',
      message:
          'This permanently removes the encrypted file and its metadata. '
          'This cannot be undone.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!ok) return;
    final failure = await ref
        .read(vaultBrowserControllerProvider.notifier)
        .secureDelete(widget.file);
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop();
    } else {
      AppSnackbar.show(context, failure.message, type: AppMessageType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.file;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    f.name,
                    style: context.textStyles.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  tooltip: f.isFavorite ? 'Unfavorite' : 'Favorite',
                  icon: Icon(
                    f.isFavorite
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: f.isFavorite ? Colors.amber : null,
                  ),
                  onPressed: () => ref
                      .read(vaultBrowserControllerProvider.notifier)
                      .toggleFavorite(f),
                ),
              ],
            ),
            Text(
              '${f.readableSize} · ${f.extension.toUpperCase()} · '
              '${f.createdAt.yMMMd}',
              style: context.textStyles.labelSmall?.copyWith(
                color: context.colors.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: Spacing.md),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 360),
              child: _buildPreview(f),
            ),
            const SizedBox(height: Spacing.lg),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _bytes == null ? null : _share,
                    icon: const Icon(Icons.ios_share_rounded),
                    label: const Text('Share'),
                  ),
                ),
                const SizedBox(width: Spacing.md),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: context.colors.error,
                    ),
                    onPressed: _delete,
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Delete'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview(VaultFile f) {
    if (_loading) return const AppLoading(label: 'Decrypting…');
    if (_error != null || _bytes == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_outline_rounded,
              size: 40,
              color: context.colors.onSurface.withValues(alpha: 0.4),
            ),
            const SizedBox(height: Spacing.sm),
            Text('$_error', style: context.textStyles.bodySmall),
          ],
        ),
      );
    }

    if (f.kind.isImage) {
      return ClipRRect(
        borderRadius: Radii.all(Radii.md),
        child: InteractiveViewer(
          child: Image.memory(_bytes!, fit: BoxFit.contain),
        ),
      );
    }
    if (f.kind.isTextLike) {
      return SingleChildScrollView(
        child: SelectableText(
          _safeUtf8(_bytes!),
          style: context.textStyles.bodySmall?.copyWith(
            fontFamily: 'monospace',
          ),
        ),
      );
    }
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.insert_drive_file_rounded,
            size: 48,
            color: context.colors.primary,
          ),
          const SizedBox(height: Spacing.sm),
          Text('Decrypted and ready', style: context.textStyles.bodyMedium),
          Text(
            'Use Share to open in another app.',
            style: context.textStyles.labelSmall,
          ),
        ],
      ),
    );
  }

  String _safeUtf8(Uint8List bytes) {
    try {
      return utf8.decode(bytes);
    } on FormatException {
      return '[binary content]';
    }
  }
}
