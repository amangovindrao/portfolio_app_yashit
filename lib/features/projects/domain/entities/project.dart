import 'package:uuid/uuid.dart';

import '../../../../shared/domain/cms_entity.dart';
import '../../../../shared/models/enums.dart';

/// A portfolio Project. Implements [CmsEntity] so it gets the full CMS lifecycle
/// (publish/draft/duplicate/archive/pin/feature/order/version) for free.
///
/// Rich, link-style metadata (repository, live demo, tech stack) is stored in
/// the `links` JSONB column rather than spread across many columns, keeping the
/// schema lean while remaining queryable.
class Project implements CmsEntity {
  const Project({
    required this.id,
    required this.workspaceId,
    required this.title,
    required this.slug,
    required this.summary,
    required this.description,
    required this.tags,
    required this.techStack,
    required this.repoUrl,
    required this.liveUrl,
    required this.demoUrl,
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

  /// Builds a fresh draft ready for the editor (client-generated UUID).
  factory Project.draft({required String workspaceId, String? createdBy}) {
    final now = DateTime.now().toUtc();
    return Project(
      id: const Uuid().v4(),
      workspaceId: workspaceId,
      title: '',
      slug: '',
      summary: '',
      description: '',
      tags: const [],
      techStack: const [],
      repoUrl: '',
      liveUrl: '',
      demoUrl: '',
      position: 0,
      isPinned: false,
      isFeatured: false,
      status: RecordStatus.draft,
      visibility: Visibility.private,
      createdAt: now,
      updatedAt: now,
      createdBy: createdBy,
      updatedBy: createdBy,
    );
  }

  factory Project.fromMap(Map<String, dynamic> map) {
    final links = (map['links'] as Map?)?.cast<String, dynamic>() ?? const {};
    List<String> strList(Object? v) =>
        (v as List?)?.map((e) => e.toString()).toList(growable: false) ??
        const [];

    return Project(
      id: map['id'] as String,
      workspaceId: map['workspace_id'] as String,
      title: map['title'] as String? ?? '',
      slug: map['slug'] as String? ?? '',
      summary: map['summary'] as String? ?? '',
      description: map['description'] as String? ?? '',
      tags: strList(map['tags']),
      techStack: strList(links['tech_stack']),
      repoUrl: links['repo'] as String? ?? '',
      liveUrl: links['live'] as String? ?? '',
      demoUrl: links['demo'] as String? ?? '',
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

  @override
  final String id;
  @override
  final String workspaceId;
  @override
  final String title;
  final String slug;
  final String summary;
  final String description;
  final List<String> tags;
  final List<String> techStack;
  final String repoUrl;
  final String liveUrl;
  final String demoUrl;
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

  bool get isPublished =>
      status == RecordStatus.active && visibility == Visibility.public;

  /// Maps to the writable DB columns. Server-managed timestamps are excluded.
  Map<String, dynamic> toMap() => {
    'id': id,
    'workspace_id': workspaceId,
    'title': title,
    'slug': slug,
    'summary': summary,
    'description': description,
    'tags': tags,
    'links': {
      'repo': repoUrl,
      'live': liveUrl,
      'demo': demoUrl,
      'tech_stack': techStack,
    },
    'position': position,
    'is_pinned': isPinned,
    'is_featured': isFeatured,
    'status': status.name,
    'visibility': visibility.name,
    if (createdBy != null) 'created_by': createdBy,
    if (updatedBy != null) 'updated_by': updatedBy,
  };

  Project copyWith({
    String? title,
    String? slug,
    String? summary,
    String? description,
    List<String>? tags,
    List<String>? techStack,
    String? repoUrl,
    String? liveUrl,
    String? demoUrl,
    int? position,
    bool? isPinned,
    bool? isFeatured,
    RecordStatus? status,
    Visibility? visibility,
  }) {
    return Project(
      id: id,
      workspaceId: workspaceId,
      title: title ?? this.title,
      slug: slug ?? this.slug,
      summary: summary ?? this.summary,
      description: description ?? this.description,
      tags: tags ?? this.tags,
      techStack: techStack ?? this.techStack,
      repoUrl: repoUrl ?? this.repoUrl,
      liveUrl: liveUrl ?? this.liveUrl,
      demoUrl: demoUrl ?? this.demoUrl,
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
