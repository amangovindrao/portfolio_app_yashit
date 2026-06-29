import 'package:uuid/uuid.dart';

import '../../../../shared/domain/cms_entity.dart';
import '../../../../shared/models/enums.dart';

/// An achievement / award entry.
class Achievement implements CmsEntity {
  const Achievement({
    required this.id,
    required this.workspaceId,
    required this.title,
    required this.description,
    required this.achievedAt,
    required this.position,
    required this.isPinned,
    required this.isFeatured,
    required this.status,
    required this.visibility,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.createdBy,
    this.updatedBy,
  });

  factory Achievement.draft({required String workspaceId, String? createdBy}) {
    final now = DateTime.now().toUtc();
    return Achievement(
      id: const Uuid().v4(),
      workspaceId: workspaceId,
      title: '',
      description: '',
      achievedAt: null,
      position: 0,
      isPinned: false,
      isFeatured: false,
      status: RecordStatus.active,
      visibility: Visibility.public,
      createdAt: now,
      updatedAt: now,
      createdBy: createdBy,
      updatedBy: createdBy,
    );
  }

  factory Achievement.fromMap(Map<String, dynamic> map) => Achievement(
    id: map['id'] as String,
    workspaceId: map['workspace_id'] as String,
    title: map['title'] as String? ?? '',
    description: map['description'] as String? ?? '',
    achievedAt: DateTime.tryParse(map['achieved_at'] as String? ?? ''),
    position: (map['position'] as num?)?.toInt() ?? 0,
    isPinned: map['is_pinned'] as bool? ?? false,
    isFeatured: map['is_featured'] as bool? ?? false,
    status: RecordStatus.fromString(map['status'] as String?),
    visibility: Visibility.fromString(map['visibility'] as String?),
    createdAt:
        DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
    updatedAt:
        DateTime.tryParse(map['updated_at'] as String? ?? '') ?? DateTime.now(),
    deletedAt: DateTime.tryParse(map['deleted_at'] as String? ?? ''),
    createdBy: map['created_by'] as String?,
    updatedBy: map['updated_by'] as String?,
  );

  @override
  final String id;
  @override
  final String workspaceId;
  @override
  final String title;
  final String description;
  final DateTime? achievedAt;
  @override
  final int position;
  @override
  final bool isPinned;
  @override
  final bool isFeatured;
  @override
  final RecordStatus status;
  @override
  final Visibility visibility;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final DateTime? deletedAt;
  @override
  final String? createdBy;
  @override
  final String? updatedBy;

  static String? _date(DateTime? d) {
    if (d == null) return null;
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year.toString().padLeft(4, '0')}-$m-$day';
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'workspace_id': workspaceId,
    'title': title,
    'description': description,
    'achieved_at': _date(achievedAt),
    'position': position,
    'is_pinned': isPinned,
    'is_featured': isFeatured,
    'status': status.name,
    'visibility': visibility.name,
    if (createdBy != null) 'created_by': createdBy,
    if (updatedBy != null) 'updated_by': updatedBy,
  };

  Achievement copyWith({
    String? title,
    String? description,
    DateTime? achievedAt,
    bool? isPinned,
    bool? isFeatured,
    RecordStatus? status,
    Visibility? visibility,
  }) {
    return Achievement(
      id: id,
      workspaceId: workspaceId,
      title: title ?? this.title,
      description: description ?? this.description,
      achievedAt: achievedAt ?? this.achievedAt,
      position: position,
      isPinned: isPinned ?? this.isPinned,
      isFeatured: isFeatured ?? this.isFeatured,
      status: status ?? this.status,
      visibility: visibility ?? this.visibility,
      createdAt: createdAt,
      updatedAt: updatedAt,
      deletedAt: deletedAt,
      createdBy: createdBy,
      updatedBy: updatedBy,
    );
  }
}
