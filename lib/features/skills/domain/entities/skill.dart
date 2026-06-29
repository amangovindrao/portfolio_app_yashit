import 'package:uuid/uuid.dart';

import '../../../../shared/domain/cms_entity.dart';
import '../../../../shared/models/enums.dart';

/// A skill entry. Implements [CmsEntity] (title maps to `name`) so it reuses the
/// exact same CMS engine as Projects — proving the architecture generalizes.
class Skill implements CmsEntity {
  const Skill({
    required this.id,
    required this.workspaceId,
    required this.name,
    required this.category,
    required this.proficiency,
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

  factory Skill.draft({required String workspaceId, String? createdBy}) {
    final now = DateTime.now().toUtc();
    return Skill(
      id: const Uuid().v4(),
      workspaceId: workspaceId,
      name: '',
      category: 'General',
      proficiency: 70,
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

  factory Skill.fromMap(Map<String, dynamic> map) => Skill(
    id: map['id'] as String,
    workspaceId: map['workspace_id'] as String,
    name: map['name'] as String? ?? '',
    category: map['category'] as String? ?? 'General',
    proficiency: (map['proficiency'] as num?)?.toInt() ?? 0,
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

  final String name;
  final String category;
  final int proficiency; // 0..100
  @override
  final String id;
  @override
  final String workspaceId;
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

  @override
  String get title => name;

  Map<String, dynamic> toMap() => {
    'id': id,
    'workspace_id': workspaceId,
    'name': name,
    'category': category,
    'proficiency': proficiency,
    'position': position,
    'is_pinned': isPinned,
    'is_featured': isFeatured,
    'status': status.name,
    'visibility': visibility.name,
    if (createdBy != null) 'created_by': createdBy,
    if (updatedBy != null) 'updated_by': updatedBy,
  };

  Skill copyWith({
    String? name,
    String? category,
    int? proficiency,
    int? position,
    bool? isPinned,
    bool? isFeatured,
    RecordStatus? status,
    Visibility? visibility,
  }) {
    return Skill(
      id: id,
      workspaceId: workspaceId,
      name: name ?? this.name,
      category: category ?? this.category,
      proficiency: proficiency ?? this.proficiency,
      position: position ?? this.position,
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
