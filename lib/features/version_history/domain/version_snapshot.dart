/// One immutable snapshot captured whenever a CMS record is created or updated.
/// Powers "Version History" (view, compare, restore) across every section.
class VersionSnapshot {
  const VersionSnapshot({
    required this.id,
    required this.version,
    required this.entityTable,
    required this.entityId,
    required this.snapshot,
    required this.createdAt,
    this.createdBy,
  });

  factory VersionSnapshot.fromMap(Map<String, dynamic> map) => VersionSnapshot(
    id: map['id'] as String,
    version: (map['version'] as num?)?.toInt() ?? 0,
    entityTable: map['entity_table'] as String? ?? '',
    entityId: map['entity_id'] as String? ?? '',
    snapshot: (map['snapshot'] as Map?)?.cast<String, dynamic>() ?? const {},
    createdAt:
        DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
    createdBy: map['created_by'] as String?,
  );

  final String id;
  final int version;
  final String entityTable;
  final String entityId;
  final Map<String, dynamic> snapshot;
  final DateTime createdAt;
  final String? createdBy;

  String get title =>
      snapshot['title']?.toString() ??
      snapshot['name']?.toString() ??
      'Version';
}
