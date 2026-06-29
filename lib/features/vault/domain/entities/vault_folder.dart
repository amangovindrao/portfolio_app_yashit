import 'package:uuid/uuid.dart';

/// A folder in the Vault tree (backed by `vault_categories`). Folders nest via
/// [parentId]; a null parent means a root folder.
class VaultFolder {
  const VaultFolder({
    required this.id,
    required this.workspaceId,
    required this.name,
    required this.parentId,
    required this.icon,
    required this.color,
    required this.position,
    required this.createdAt,
  });

  factory VaultFolder.create({
    required String workspaceId,
    required String name,
    String? parentId,
    String? icon,
    String? color,
  }) {
    return VaultFolder(
      id: const Uuid().v4(),
      workspaceId: workspaceId,
      name: name,
      parentId: parentId,
      icon: icon,
      color: color,
      position: 0,
      createdAt: DateTime.now().toUtc(),
    );
  }

  factory VaultFolder.fromMap(Map<String, dynamic> map) => VaultFolder(
    id: map['id'] as String,
    workspaceId: map['workspace_id'] as String,
    name: map['name'] as String? ?? 'Folder',
    parentId: map['parent_id'] as String?,
    icon: map['icon'] as String?,
    color: map['color'] as String?,
    position: (map['position'] as num?)?.toInt() ?? 0,
    createdAt:
        DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
  );

  final String id;
  final String workspaceId;
  final String name;
  final String? parentId;
  final String? icon;
  final String? color;
  final int position;
  final DateTime createdAt;

  Map<String, dynamic> toInsertMap({String? createdBy}) => {
    'id': id,
    'workspace_id': workspaceId,
    'name': name,
    'parent_id': parentId,
    'icon': icon,
    'color': color,
    'position': position,
    if (createdBy != null) 'created_by': createdBy,
    if (createdBy != null) 'updated_by': createdBy,
  };
}
