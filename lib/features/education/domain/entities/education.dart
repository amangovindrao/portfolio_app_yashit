import 'package:uuid/uuid.dart';

import '../../../../shared/domain/cms_entity.dart';
import '../../../../shared/models/enums.dart';

/// An education entry. `title` maps to the institution for the CMS engine.
class Education implements CmsEntity {
  const Education({
    required this.id,
    required this.workspaceId,
    required this.institution,
    required this.degree,
    required this.field,
    required this.location,
    required this.grade,
    required this.description,
    required this.startDate,
    required this.endDate,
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

  factory Education.draft({required String workspaceId, String? createdBy}) {
    final now = DateTime.now().toUtc();
    return Education(
      id: const Uuid().v4(),
      workspaceId: workspaceId,
      institution: '',
      degree: '',
      field: '',
      location: '',
      grade: '',
      description: '',
      startDate: null,
      endDate: null,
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

  factory Education.fromMap(Map<String, dynamic> map) => Education(
    id: map['id'] as String,
    workspaceId: map['workspace_id'] as String,
    institution: map['institution'] as String? ?? '',
    degree: map['degree'] as String? ?? '',
    field: map['field'] as String? ?? '',
    location: map['location'] as String? ?? '',
    grade: map['grade'] as String? ?? '',
    description: map['description'] as String? ?? '',
    startDate: DateTime.tryParse(map['start_date'] as String? ?? ''),
    endDate: DateTime.tryParse(map['end_date'] as String? ?? ''),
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

  final String institution;
  final String degree;
  final String field;
  final String location;
  final String grade;
  final String description;
  final DateTime? startDate;
  final DateTime? endDate;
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
  String get title => institution.isEmpty ? degree : institution;

  static String? _date(DateTime? d) {
    if (d == null) return null;
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year.toString().padLeft(4, '0')}-$m-$day';
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'workspace_id': workspaceId,
    'institution': institution,
    'degree': degree,
    'field': field,
    'location': location,
    'grade': grade,
    'description': description,
    'start_date': _date(startDate),
    'end_date': _date(endDate),
    'position': position,
    'is_pinned': isPinned,
    'is_featured': isFeatured,
    'status': status.name,
    'visibility': visibility.name,
    if (createdBy != null) 'created_by': createdBy,
    if (updatedBy != null) 'updated_by': updatedBy,
  };

  Education copyWith({
    String? institution,
    String? degree,
    String? field,
    String? location,
    String? grade,
    String? description,
    DateTime? startDate,
    DateTime? endDate,
    bool? isPinned,
    bool? isFeatured,
    RecordStatus? status,
    Visibility? visibility,
  }) {
    return Education(
      id: id,
      workspaceId: workspaceId,
      institution: institution ?? this.institution,
      degree: degree ?? this.degree,
      field: field ?? this.field,
      location: location ?? this.location,
      grade: grade ?? this.grade,
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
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
