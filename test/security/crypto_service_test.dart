import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_os/core/security/crypto_service.dart';

void main() {
  const crypto = CryptoService();

  group('CryptoService — keys & PIN', () {
    test('generated master key is 32 bytes (AES-256)', () {
      final key = crypto.generateMasterKey();
      expect(base64Decode(key).length, 32);
    });

    test('PIN hashing is salted and verifiable', () {
      final salt = crypto.generateSalt();
      final hash = crypto.hashPin('123456', salt);
      expect(crypto.verifyPin('123456', salt, hash), isTrue);
      expect(crypto.verifyPin('000000', salt, hash), isFalse);
    });

    test('same PIN with different salts yields different hashes', () {
      final h1 = crypto.hashPin('1234', crypto.generateSalt());
      final h2 = crypto.hashPin('1234', crypto.generateSalt());
      expect(h1, isNot(equals(h2)));
    });
  });

  group('CryptoService — file encryption (AES-256-CBC)', () {
    test('bytes round-trip through encrypt/decrypt', () {
      final key = crypto.generateMasterKey();
      final data = Uint8List.fromList(List<int>.generate(5000, (i) => i % 256));

      final enc = crypto.encryptBytes(data, key);
      // Ciphertext must differ from plaintext.
      expect(enc.bytes, isNot(equals(data)));

      final dec = crypto.decryptBytes(enc.bytes, enc.ivBase64, key);
      expect(dec, equals(data));
    });

    test('decryption with the wrong key does not recover the data', () {
      final key = crypto.generateMasterKey();
      final wrong = crypto.generateMasterKey();
      final data = Uint8List.fromList(utf8.encode('top secret document'));

      final enc = crypto.encryptBytes(data, key);
      Uint8List? recovered;
      try {
        recovered = crypto.decryptBytes(enc.bytes, enc.ivBase64, wrong);
      } on Object {
        recovered = null;
      }
      expect(recovered == null || !_eq(recovered, data), isTrue);
    });

    test('checksum is stable for identical content', () {
      final a = Uint8List.fromList([1, 2, 3, 4, 5]);
      final b = Uint8List.fromList([1, 2, 3, 4, 5]);
      expect(crypto.checksum(a), crypto.checksum(b));
      expect(
        crypto.checksum(a),
        isNot(crypto.checksum(Uint8List.fromList([9]))),
      );
    });
  });
}

bool _eq(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
