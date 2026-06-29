import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart';

/// Cryptographic primitives for the app.
///
/// Powers:
///  * PIN hashing (salted SHA-256) — never store the raw PIN.
///  * Vault file encryption (AES-256-CBC) — used to encrypt private documents
///    before they ever leave the device.
///
/// The master key itself lives in [SecureStorageService] (OS keystore), never
/// in plain storage or source.
class CryptoService {
  const CryptoService();

  /// Returns a cryptographically-strong random key (base64) for the vault.
  String generateMasterKey() {
    final rng = Random.secure();
    final bytes = List<int>.generate(32, (_) => rng.nextInt(256));
    return base64Encode(bytes);
  }

  String generateSalt() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return base64Encode(bytes);
  }

  /// Salted hash for PIN verification.
  String hashPin(String pin, String salt) {
    final digest = sha256.convert(utf8.encode('$salt:$pin'));
    return digest.toString();
  }

  bool verifyPin(String pin, String salt, String expectedHash) =>
      hashPin(pin, salt) == expectedHash;

  /// AES-256-CBC encrypt. Returns `iv:cipher` (both base64).
  String encryptText(String plain, String base64Key) {
    final key = Key.fromBase64(base64Key);
    final iv = IV.fromSecureRandom(16);
    final encrypter = Encrypter(AES(key, mode: AESMode.cbc));
    final encrypted = encrypter.encrypt(plain, iv: iv);
    return '${iv.base64}:${encrypted.base64}';
  }

  String decryptText(String payload, String base64Key) {
    final parts = payload.split(':');
    final iv = IV.fromBase64(parts[0]);
    final cipher = Encrypted.fromBase64(parts[1]);
    final key = Key.fromBase64(base64Key);
    final encrypter = Encrypter(AES(key, mode: AESMode.cbc));
    return encrypter.decrypt(cipher, iv: iv);
  }

  // ── Binary (file) encryption ───────────────────────────────────────────────

  /// AES-256-CBC encrypt of raw bytes. Returns the ciphertext plus the random
  /// IV (base64). The IV is stored alongside the file row (it is not secret);
  /// the key never leaves the device keystore.
  ({Uint8List bytes, String ivBase64}) encryptBytes(
    List<int> data,
    String base64Key,
  ) {
    final key = Key.fromBase64(base64Key);
    final iv = IV.fromSecureRandom(16);
    final encrypter = Encrypter(AES(key, mode: AESMode.cbc));
    final encrypted = encrypter.encryptBytes(data, iv: iv);
    return (bytes: Uint8List.fromList(encrypted.bytes), ivBase64: iv.base64);
  }

  /// AES-256-CBC decrypt of raw bytes using the stored IV.
  Uint8List decryptBytes(List<int> cipher, String ivBase64, String base64Key) {
    final key = Key.fromBase64(base64Key);
    final iv = IV.fromBase64(ivBase64);
    final encrypter = Encrypter(AES(key, mode: AESMode.cbc));
    final decrypted = encrypter.decryptBytes(
      Encrypted(Uint8List.fromList(cipher)),
      iv: iv,
    );
    return Uint8List.fromList(decrypted);
  }

  /// SHA-256 checksum (hex) for integrity verification of a file.
  String checksum(List<int> data) => sha256.convert(data).toString();
}
