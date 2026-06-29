import 'package:uuid/uuid.dart';

import '../../../../shared/domain/cms_entity.dart';
import '../../../../shared/models/enums.dart';

/// A certificate / credential entry.
class Certificate implements CmsEntity {
  const Certificate({
    required this.id,
    required this.workspaceId,
    required this.title,
    required this.issuer,
    required this.credentialId,
    required this.credentialUrl,
    required this.storagePath,
    required this.issuedAt,
    required this.expiresAt,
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

  factory Certificate.draft({required String workspaceId, String? createdBy}) {
    final now = DateTime.now().toUtc();
    return Certificate(
      id: const Uuid().v4(),
      workspaceId: workspaceId,
      title: '',
      issuer: '',
      credentialId: '',
      credentialUrl: '',
      storagePath: '',
      issuedAt: null,
      expiresAt: null,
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

  factory Certificate.fromMap(Map<String, dynamic> map) => Certificate(
    id: map['id'] as String,
    workspaceId: map['workspace_id'] as String,
    title: map['title'] as String? ?? '',
    issuer: map['issuer'] as String? ?? '',
    credentialId: map['credential_id'] as String? ?? '',
    credentialUrl: map['credential_url'] as String? ?? '',
    storagePath: map['storage_path'] as String? ?? '',
    issuedAt: DateTime.tryParse(map['issued_at'] as String? ?? ''),
    expiresAt: DateTime.tryParse(map['expires_at'] as String? ?? ''),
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
  final String issuer;
  final String credentialId;
  final String credentialUrl;
  final String storagePath;
  final DateTime? issuedAt;
  final DateTime? expiresAt;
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

  bool get isExpired =>
      expiresAt != null && expiresAt!.isBefore(DateTime.now());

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
    'issuer': issuer,
    'credential_id': credentialId,
    'credential_url': credentialUrl,
    'storage_path': storagePath,
    'issued_at': _date(issuedAt),
    'expires_at': _date(expiresAt),
    'position': position,
    'is_pinned': isPinned,
    'is_featured': isFeatured,
    'status': status.name,
    'visibility': visibility.name,
    if (createdBy != null) 'created_by': createdBy,
    if (updatedBy != null) 'updated_by': updatedBy,
  };

  Certificate copyWith({
    String? title,
    String? issuer,
    String? credentialId,
    String? credentialUrl,
    String? storagePath,
    DateTime? issuedAt,
    DateTime? expiresAt,
    bool? isPinned,
    bool? isFeatured,
    RecordStatus? status,
    Visibility? visibility,
  }) {
    return Certificate(
      id: id,
      workspaceId: workspaceId,
      title: title ?? this.title,
      issuer: issuer ?? this.issuer,
      credentialId: credentialId ?? this.credentialId,
      credentialUrl: credentialUrl ?? this.credentialUrl,
      storagePath: storagePath ?? this.storagePath,
      issuedAt: issuedAt ?? this.issuedAt,
      expiresAt: expiresAt ?? this.expiresAt,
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
