import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/db_tables.dart';
import '../../../../core/error/error_mapper.dart';
import '../../../../core/result/result.dart';
import '../../../../core/security/crypto_service.dart';
import '../../../../infrastructure/supabase/supabase_service.dart';
import '../../../../shared/models/enums.dart';
import '../../domain/entities/vault_file.dart';
import '../../domain/entities/vault_folder.dart';
import '../services/vault_key_service.dart';

/// All Vault persistence. Files are AES-256 encrypted on this device before
/// upload; only ciphertext ever reaches Supabase Storage. The decryption key
/// is fetched from the keystore via [VaultKeyService] and never persisted with
/// the data. Tenant isolation is additionally enforced by Storage + table RLS.
class VaultRepository {
  VaultRepository(this._supa, this._crypto, this._keys);

  final SupabaseService _supa;
  final CryptoService _crypto;
  final VaultKeyService _keys;

  static const _bucket = 'vault';
  SupabaseClient get _c => _supa.client;

  Future<Result<R>> _guard<R>(Future<R> Function() action) async {
    try {
      return Result.success(await action());
    } on Object catch (e, s) {
      return Result.failure(ErrorMapper.map(e, s));
    }
  }

  // ── Folders ────────────────────────────────────────────────────────────────
  Future<Result<List<VaultFolder>>> listFolders(
    String workspaceId,
    String? parentId,
  ) {
    return _guard(() async {
      var q = _c
          .from(DbTables.vaultCategories)
          .select()
          .eq('workspace_id', workspaceId);
      q = parentId == null
          ? q.isFilter('parent_id', null)
          : q.eq('parent_id', parentId);
      final rows = await q.order('name');
      return rows
          .cast<Map<String, dynamic>>()
          .map(VaultFolder.fromMap)
          .toList(growable: false);
    });
  }

  Future<Result<VaultFolder>> createFolder(
    VaultFolder folder, {
    String? createdBy,
  }) {
    return _guard(() async {
      final row = await _c
          .from(DbTables.vaultCategories)
          .insert(folder.toInsertMap(createdBy: createdBy))
          .select()
          .single();
      return VaultFolder.fromMap(row);
    });
  }

  Future<Result<void>> renameFolder(
    String workspaceId,
    String id,
    String name,
  ) {
    return _guard(() async {
      await _c
          .from(DbTables.vaultCategories)
          .update({'name': name})
          .eq('workspace_id', workspaceId)
          .eq('id', id);
    });
  }

  Future<Result<void>> deleteFolder(String workspaceId, String id) {
    return _guard(() async {
      await _c
          .from(DbTables.vaultCategories)
          .delete()
          .eq('workspace_id', workspaceId)
          .eq('id', id);
    });
  }

  // ── Files: listing & search ─────────────────────────────────────────────--
  Future<Result<List<VaultFile>>> listFiles(
    String workspaceId, {
    String? folderId,
    bool favoritesOnly = false,
    bool trashed = false,
    String? search,
  }) {
    return _guard(() async {
      var q = _c
          .from(DbTables.vaultFiles)
          .select()
          .eq('workspace_id', workspaceId);

      q = trashed ? q.eq('status', 'deleted') : q.neq('status', 'deleted');

      final term = search?.trim();
      if (term != null && term.isNotEmpty) {
        final esc = term.replaceAll(',', ' ');
        q = q.or(
          'name.ilike.%$esc%,ocr_text.ilike.%$esc%,original_name.ilike.%$esc%',
        );
      } else if (favoritesOnly) {
        q = q.eq('is_favorite', true);
      } else {
        q = folderId == null
            ? q.isFilter('folder_id', null)
            : q.eq('folder_id', folderId);
      }

      final rows = await q.order('created_at', ascending: false);
      return rows
          .cast<Map<String, dynamic>>()
          .map(VaultFile.fromMap)
          .toList(growable: false);
    });
  }

  // ── Files: upload (encrypt locally → store ciphertext) ──────────────────--
  Future<Result<VaultFile>> uploadFile({
    required String workspaceId,
    required String fileName,
    required Uint8List bytes,
    String? folderId,
    String mimeType = 'application/octet-stream',
    String? docCategory,
    List<String> tags = const [],
    String? ocrText,
    String? createdBy,
  }) {
    return _guard(() async {
      final key = await _keys.keyFor(workspaceId);
      final encrypted = _crypto.encryptBytes(bytes, key);
      final id = const Uuid().v4();
      final path = '$workspaceId/$id.enc';
      final extension = fileName.contains('.') ? fileName.split('.').last : '';

      await _c.storage
          .from(_bucket)
          .uploadBinary(
            path,
            encrypted.bytes,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'application/octet-stream',
            ),
          );

      final row = await _c
          .from(DbTables.vaultFiles)
          .insert({
            'id': id,
            'workspace_id': workspaceId,
            'folder_id': folderId,
            'name': fileName,
            'original_name': fileName,
            'storage_path': path,
            'extension': extension,
            'mime_type': mimeType,
            'size_bytes': bytes.length,
            'iv': encrypted.ivBase64,
            'encrypted': true,
            'doc_category': docCategory,
            'tags': tags,
            'ocr_text': ocrText,
            'checksum': _crypto.checksum(bytes),
            'status': RecordStatus.active.name,
            'visibility': Visibility.private.name,
            if (createdBy != null) 'created_by': createdBy,
            if (createdBy != null) 'updated_by': createdBy,
          })
          .select()
          .single();

      return VaultFile.fromMap(row);
    });
  }

  // ── Files: download (fetch ciphertext → decrypt locally) ────────────────--
  Future<Result<Uint8List>> downloadBytes(VaultFile file) {
    return _guard(() async {
      final cipher = await _c.storage.from(_bucket).download(file.storagePath);
      if (!file.encrypted) return cipher;
      final key = await _keys.keyFor(file.workspaceId);
      return _crypto.decryptBytes(cipher, file.iv, key);
    });
  }

  // ── Files: mutations ────────────────────────────────────────────────────--
  Future<Result<void>> _patch(
    String workspaceId,
    String id,
    Map<String, dynamic> patch,
  ) {
    return _guard(() async {
      await _c
          .from(DbTables.vaultFiles)
          .update(patch)
          .eq('workspace_id', workspaceId)
          .eq('id', id);
    });
  }

  Future<Result<void>> rename(String workspaceId, String id, String name) =>
      _patch(workspaceId, id, {'name': name});

  Future<Result<void>> move(String workspaceId, String id, String? folderId) =>
      _patch(workspaceId, id, {'folder_id': folderId});

  Future<Result<void>> setFavorite(
    String workspaceId,
    String id, {
    required bool favorite,
  }) => _patch(workspaceId, id, {'is_favorite': favorite});

  Future<Result<void>> setTags(
    String workspaceId,
    String id,
    List<String> tags,
  ) => _patch(workspaceId, id, {'tags': tags});

  Future<Result<void>> softDelete(String workspaceId, String id) =>
      _patch(workspaceId, id, {
        'status': RecordStatus.deleted.name,
        'deleted_at': DateTime.now().toUtc().toIso8601String(),
      });

  Future<Result<void>> restore(String workspaceId, String id) => _patch(
    workspaceId,
    id,
    {'status': RecordStatus.active.name, 'deleted_at': null},
  );

  /// Secure delete: removes the ciphertext object then the metadata row.
  Future<Result<void>> secureDelete(VaultFile file) {
    return _guard(() async {
      await _c.storage.from(_bucket).remove([file.storagePath]);
      await _c
          .from(DbTables.vaultFiles)
          .delete()
          .eq('workspace_id', file.workspaceId)
          .eq('id', file.id);
    });
  }
}
