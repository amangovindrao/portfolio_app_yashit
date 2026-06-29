import '../../../../core/constants/storage_keys.dart';
import '../../../../core/security/crypto_service.dart';
import '../../../../core/storage/secure_storage_service.dart';

/// Manages the per-workspace AES master key.
///
/// The key is generated once and stored only in the OS keystore
/// ([SecureStorageService]) — never in the database or alongside the files. A
/// separate key per workspace keeps tenants cryptographically isolated.
class VaultKeyService {
  VaultKeyService(this._secure, this._crypto);

  final SecureStorageService _secure;
  final CryptoService _crypto;

  String _keyName(String workspaceId) =>
      '${StorageKeys.vaultMasterKey}.$workspaceId';

  /// Returns the workspace key, generating and persisting it on first use.
  Future<String> keyFor(String workspaceId) async {
    final name = _keyName(workspaceId);
    final existing = await _secure.read(name);
    if (existing != null && existing.isNotEmpty) return existing;
    final key = _crypto.generateMasterKey();
    await _secure.write(name, key);
    return key;
  }

  Future<bool> hasKey(String workspaceId) =>
      _secure.contains(_keyName(workspaceId));
}
