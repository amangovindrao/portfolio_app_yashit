import 'package:uuid/uuid.dart';

import '../../../../shared/domain/cms_entity.dart';
import '../../../../shared/models/enums.dart';

/// A work-experience entry. `title` maps to the role so it reuses the CMS engine.
class Experience implements CmsEntity {
  const Experience({
    required this.id,
    required this.workspaceId,
    required this.company,
    required this.role,
    required this.employmentType,
    required this.location,
    required this.website,
    required this.technologies,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.isCurrent,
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

  factory Experience.draft({required String workspaceId, String? createdBy}) {
    final now = DateTime.now().toUtc();
    return Experience(
      id: const Uuid().v4(),
      workspaceId: workspaceId,
      company: '',
      role: '',
      employmentType: 'Full-time',
      location: '',
      website: '',
      technologies: const [],
      description: '',
      startDate: null,
      endDate: null,
      isCurrent: false,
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

  factory Experience.fromMap(Map<String, dynamic> map) {
    List<String> strList(Object? v) =>
        (v as List?)?.map((e) => e.toString()).toList(growable: false) ??
        const [];
    return Experience(
      id: map['id'] as String,
      workspaceId: map['workspace_id'] as String,
      company: map['company'] as String? ?? '',
      role: map['role'] as String? ?? '',
      employmentType: map['employment_type'] as String? ?? '',
      location: map['location'] as String? ?? '',
      website: map['website'] as String? ?? '',
      technologies: strList(map['technologies']),
      description: map['description'] as String? ?? '',
      startDate: DateTime.tryParse(map['start_date'] as String? ?? ''),
      endDate: DateTime.tryParse(map['end_date'] as String? ?? ''),
      isCurrent: map['is_current'] as bool? ?? false,
      position: (map['position'] as num?)?.toInt() ?? 0,
      isPinned: map['is_pinned'] as bool? ?? false,
      isFeatured: map['is_featured'] as bool? ?? false,
      status: RecordStatus.fromString(map['status'] as String?),
      visibility: Visibility.fromString(map['visibility'] as String?),
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse(map['updated_at'] as String? ?? '') ??
          DateTime.now(),
      deletedAt: DateTime.tryParse(map['deleted_at'] as String? ?? ''),
      createdBy: map['created_by'] as String?,
      updatedBy: map['updated_by'] as String?,
    );
  }

  final String company;
  final String role;
  final String employmentType;
  final String location;
  final String website;
  final List<String> technologies;
  final String description;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isCurrent;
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
  String get title => role.isEmpty ? company : role;

  static String? _date(DateTime? d) {
    if (d == null) return null;
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year.toString().padLeft(4, '0')}-$m-$day';
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'workspace_id': workspaceId,
    'company': company,
    'role': role,
    'employment_type': employmentType,
    'location': location,
    'website': website,
    'technologies': technologies,
    'description': description,
    'start_date': _date(startDate),
    'end_date': _date(endDate),
    'is_current': isCurrent,
    'position': position,
    'is_pinned': isPinned,
    'is_featured': isFeatured,
    'status': status.name,
    'visibility': visibility.name,
    if (createdBy != null) 'created_by': createdBy,
    if (updatedBy != null) 'updated_by': updatedBy,
  };

  Experience copyWith({
    String? company,
    String? role,
    String? employmentType,
    String? location,
    String? website,
    List<String>? technologies,
    String? description,
    DateTime? startDate,
    DateTime? endDate,
    bool? isCurrent,
    bool? isPinned,
    bool? isFeatured,
    RecordStatus? status,
    Visibility? visibility,
  }) {
    return Experience(
      id: id,
      workspaceId: workspaceId,
      company: company ?? this.company,
      role: role ?? this.role,
      employmentType: employmentType ?? this.employmentType,
      location: location ?? this.location,
      website: website ?? this.website,
      technologies: technologies ?? this.technologies,
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isCurrent: isCurrent ?? this.isCurrent,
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
