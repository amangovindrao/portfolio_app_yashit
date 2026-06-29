import '../../../../shared/models/enums.dart';

/// File kinds the Vault recognises (drives icon + preview strategy). Unknown
/// types still upload/download fine — they just use a generic icon.
enum VaultFileKind {
  image,
  video,
  audio,
  pdf,
  document,
  spreadsheet,
  presentation,
  archive,
  code,
  text,
  other;

  static VaultFileKind fromExtension(String ext) {
    final e = ext.toLowerCase().replaceAll('.', '');
    const images = {'png', 'jpg', 'jpeg', 'gif', 'webp', 'bmp', 'heic', 'svg'};
    const videos = {'mp4', 'mov', 'mkv', 'avi', 'webm'};
    const audio = {'mp3', 'wav', 'aac', 'm4a', 'flac'};
    const docs = {'doc', 'docx', 'odt'};
    const sheets = {'xls', 'xlsx', 'csv', 'ods'};
    const slides = {'ppt', 'pptx', 'key'};
    const archives = {'zip', 'rar', '7z', 'tar', 'gz', 'apk', 'ipa'};
    const code = {
      'json',
      'yaml',
      'yml',
      'dart',
      'js',
      'ts',
      'py',
      'java',
      'kt',
      'sql',
      'sh',
      'env',
    };
    const text = {'txt', 'md', 'markdown', 'log'};
    if (images.contains(e)) return VaultFileKind.image;
    if (videos.contains(e)) return VaultFileKind.video;
    if (audio.contains(e)) return VaultFileKind.audio;
    if (e == 'pdf') return VaultFileKind.pdf;
    if (docs.contains(e)) return VaultFileKind.document;
    if (sheets.contains(e)) return VaultFileKind.spreadsheet;
    if (slides.contains(e)) return VaultFileKind.presentation;
    if (archives.contains(e)) return VaultFileKind.archive;
    if (code.contains(e)) return VaultFileKind.code;
    if (text.contains(e)) return VaultFileKind.text;
    return VaultFileKind.other;
  }

  bool get isImage => this == VaultFileKind.image;
  bool get isTextLike =>
      this == VaultFileKind.text || this == VaultFileKind.code;
}

/// An encrypted file stored in the Vault. The bytes in Storage are AES-256
/// ciphertext; [iv] is the per-file initialization vector. The key is never
/// stored here — it lives in the device keystore.
class VaultFile {
  const VaultFile({
    required this.id,
    required this.workspaceId,
    required this.folderId,
    required this.name,
    required this.originalName,
    required this.storagePath,
    required this.extension,
    required this.mimeType,
    required this.sizeBytes,
    required this.iv,
    required this.encrypted,
    required this.docCategory,
    required this.tags,
    required this.isFavorite,
    required this.ocrText,
    required this.checksum,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.createdBy,
  });

  factory VaultFile.fromMap(Map<String, dynamic> map) {
    List<String> strList(Object? v) =>
        (v as List?)?.map((e) => e.toString()).toList(growable: false) ??
        const [];
    return VaultFile(
      id: map['id'] as String,
      workspaceId: map['workspace_id'] as String,
      folderId: map['folder_id'] as String?,
      name: map['name'] as String? ?? 'file',
      originalName: map['original_name'] as String? ?? '',
      storagePath: map['storage_path'] as String? ?? '',
      extension: map['extension'] as String? ?? '',
      mimeType: map['mime_type'] as String? ?? 'application/octet-stream',
      sizeBytes: (map['size_bytes'] as num?)?.toInt() ?? 0,
      iv: map['iv'] as String? ?? '',
      encrypted: map['encrypted'] as bool? ?? true,
      docCategory: map['doc_category'] as String?,
      tags: strList(map['tags']),
      isFavorite: map['is_favorite'] as bool? ?? false,
      ocrText: map['ocr_text'] as String?,
      checksum: map['checksum'] as String?,
      status: RecordStatus.fromString(map['status'] as String?),
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse(map['updated_at'] as String? ?? '') ??
          DateTime.now(),
      deletedAt: DateTime.tryParse(map['deleted_at'] as String? ?? ''),
      createdBy: map['created_by'] as String?,
    );
  }

  final String id;
  final String workspaceId;
  final String? folderId;
  final String name;
  final String originalName;
  final String storagePath;
  final String extension;
  final String mimeType;
  final int sizeBytes;
  final String iv;
  final bool encrypted;
  final String? docCategory;
  final List<String> tags;
  final bool isFavorite;
  final String? ocrText;
  final String? checksum;
  final RecordStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String? createdBy;

  VaultFileKind get kind => VaultFileKind.fromExtension(extension);
  bool get isTrashed => status == RecordStatus.deleted;

  String get readableSize {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    if (sizeBytes < 1024 * 1024 * 1024) {
      return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(sizeBytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }
}
