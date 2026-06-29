import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// OS-keystore backed storage for secrets (tokens, PIN hash, vault keys).
///
/// Tokens are NEVER written to plain preferences or Hive. On Android we opt
/// into EncryptedSharedPreferences; on Apple platforms the Keychain is used
/// with first-unlock accessibility so background refresh still works.
class SecureStorageService {
  SecureStorageService([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(encryptedSharedPreferences: true),
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock,
            ),
          );

  final FlutterSecureStorage _storage;

  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  Future<String?> read(String key) => _storage.read(key: key);

  Future<void> delete(String key) => _storage.delete(key: key);

  Future<bool> contains(String key) => _storage.containsKey(key: key);

  /// Wipes all secrets — call on secure logout / account deletion.
  Future<void> clear() => _storage.deleteAll();
}
