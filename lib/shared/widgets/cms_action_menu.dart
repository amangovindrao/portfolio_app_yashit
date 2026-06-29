import 'package:flutter/material.dart' hide Visibility;

import '../domain/cms_entity.dart';
import '../models/enums.dart';

/// The full set of lifecycle actions available on any CMS record.
enum CmsAction {
  edit,
  preview,
  duplicate,
  publish,
  unpublish,
  pin,
  unpin,
  feature,
  unfeature,
  archive,
  restore,
  delete,
  versionHistory,
}

/// A single overflow menu exposing every lifecycle action for a record. Labels
/// adapt to the entity's current state (e.g. Publish vs Unpublish). Reused by
/// every CMS section so the action vocabulary is identical everywhere.
class CmsActionMenu extends StatelessWidget {
  const CmsActionMenu({
    required this.entity,
    required this.onSelected,
    super.key,
  });

  final CmsEntity entity;
  final ValueChanged<CmsAction> onSelected;

  @override
  Widget build(BuildContext context) {
    final isPublished =
        entity.status == RecordStatus.active &&
        entity.visibility == Visibility.public;
    final isArchived = entity.status == RecordStatus.archived;
    final isDeleted = entity.status == RecordStatus.deleted;

    return PopupMenuButton<CmsAction>(
      icon: const Icon(Icons.more_horiz_rounded),
      onSelected: onSelected,
      itemBuilder: (context) => [
        _item(CmsAction.edit, Icons.edit_rounded, 'Edit'),
        _item(CmsAction.preview, Icons.visibility_rounded, 'Preview'),
        _item(CmsAction.duplicate, Icons.copy_rounded, 'Duplicate'),
        const PopupMenuDivider(),
        if (isPublished)
          _item(CmsAction.unpublish, Icons.unpublished_rounded, 'Unpublish')
        else
          _item(CmsAction.publish, Icons.public_rounded, 'Publish'),
        if (entity.isPinned)
          _item(CmsAction.unpin, Icons.push_pin_outlined, 'Unpin')
        else
          _item(CmsAction.pin, Icons.push_pin_rounded, 'Pin'),
        if (entity.isFeatured)
          _item(CmsAction.unfeature, Icons.star_border_rounded, 'Unfeature')
        else
          _item(CmsAction.feature, Icons.star_rounded, 'Feature'),
        const PopupMenuDivider(),
        if (isArchived || isDeleted)
          _item(CmsAction.restore, Icons.restore_rounded, 'Restore')
        else
          _item(CmsAction.archive, Icons.archive_rounded, 'Archive'),
        _item(
          CmsAction.versionHistory,
          Icons.history_rounded,
          'Version history',
        ),
        _item(
          CmsAction.delete,
          Icons.delete_outline_rounded,
          'Delete',
          danger: true,
        ),
      ],
    );
  }

  PopupMenuItem<CmsAction> _item(
    CmsAction action,
    IconData icon,
    String label, {
    bool danger = false,
  }) {
    return PopupMenuItem<CmsAction>(
      value: action,
      child: Row(
        children: [
          Icon(icon, size: 18, color: danger ? Colors.red : null),
          const SizedBox(width: 12),
          Text(
            label,
            style: danger ? const TextStyle(color: Colors.red) : null,
          ),
        ],
      ),
    );
  }
}
