import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/security/backup_cipher.dart';

Uint8List _hexToBytes(String hex) {
  final clean = hex.replaceAll(' ', '');
  final out = Uint8List(clean.length ~/ 2);
  for (var i = 0; i < out.length; i++) {
    out[i] = int.parse(clean.substring(i * 2, i * 2 + 2), radix: 16);
  }
  return out;
}

String _bytesToHex(Uint8List bytes) {
  final buffer = StringBuffer();
  for (final b in bytes) {
    buffer.write(b.toRadixString(16).padLeft(2, '0'));
  }
  return buffer.toString();
}

void main() {
  group('BackupCipher — PBKDF2-HMAC-SHA256', () {
    test('matches official PBKDF2-HMAC-SHA256 test vectors (c=1 and c=2)', () {
      final dk1 = BackupCipher.deriveKeyPbkdf2(
        passphrase: 'password',
        salt: Uint8List.fromList(utf8.encode('salt')),
        iterations: 1,
        derivedKeyLength: 32,
      );
      expect(
        _bytesToHex(dk1),
        equals(
          '120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b',
        ),
      );

      final dk2 = BackupCipher.deriveKeyPbkdf2(
        passphrase: 'password',
        salt: Uint8List.fromList(utf8.encode('salt')),
        iterations: 2,
        derivedKeyLength: 32,
      );
      expect(
        _bytesToHex(dk2),
        equals(
          'ae4d0c95af6b46d32d0adff928f06dd02a303f8ef3c251dfd6e2d85a95474c43',
        ),
      );
    });
  });

  group('BackupCipher — NIST SP 800-38D AES-256-GCM Test Vectors', () {
    test('Test Case 13: zero key, zero IV, empty plaintext & AAD', () {
      final key = Uint8List(32);
      final iv = Uint8List(12);
      final encrypted = BackupCipher.encryptAes256Gcm(
        key: key,
        nonce: iv,
        plaintext: Uint8List(0),
      );

      expect(encrypted.ciphertext, isEmpty);
      expect(
        _bytesToHex(encrypted.authTag),
        equals('530f8afbc74536b9a963b4f1c4cb738b'),
      );

      final decrypted = BackupCipher.decryptAes256Gcm(
        key: key,
        nonce: iv,
        ciphertext: encrypted.ciphertext,
        authTag: encrypted.authTag,
      );
      expect(decrypted, isEmpty);
    });

    test('Test Case 14: zero key, zero IV, 16-byte zero plaintext', () {
      final key = Uint8List(32);
      final iv = Uint8List(12);
      final plaintext = Uint8List(16);

      final encrypted = BackupCipher.encryptAes256Gcm(
        key: key,
        nonce: iv,
        plaintext: plaintext,
      );

      expect(
        _bytesToHex(encrypted.ciphertext),
        equals('cea7403d4d606b6e074ec5d3baf39d18'),
      );
      expect(
        _bytesToHex(encrypted.authTag),
        equals('d0d1c8a799996bf0265b98b5d48ab919'),
      );

      final decrypted = BackupCipher.decryptAes256Gcm(
        key: key,
        nonce: iv,
        ciphertext: encrypted.ciphertext,
        authTag: encrypted.authTag,
      );
      expect(decrypted, equals(plaintext));
    });

    test('Test Case 16: non-zero key, 60-byte plaintext, and 20-byte AAD', () {
      final key = _hexToBytes(
        'feffe9928665731c6d6a8f9467308308feffe9928665731c6d6a8f9467308308',
      );
      final iv = _hexToBytes('cafebabefacedbaddecaf888');
      final plaintext = _hexToBytes(
        'd9313225f88406e5a55909c5aff5269a'
        '86a7a9531534f7da2e4c303d8a318a72'
        '1c3c0c95956809532fcf0e2449a6b525'
        'b16aedf5aa0de657ba637b39',
      );
      final aad = _hexToBytes('feedfacedeadbeeffeedfacedeadbeefabaddad2');

      final encrypted = BackupCipher.encryptAes256Gcm(
        key: key,
        nonce: iv,
        plaintext: plaintext,
        aad: aad,
      );

      expect(
        _bytesToHex(encrypted.ciphertext),
        equals(
          '522dc1f099567d07f47f37a32a84427d'
          '643a8cdcbfe5c0c97598a2bd2555d1aa'
          '8cb08e48590dbb3da7b08b1056828838'
          'c5f61e6393ba7a0abcc9f662',
        ),
      );
      expect(
        _bytesToHex(encrypted.authTag),
        equals('76fc6ece0f4e1768cddf8853bb2d551b'),
      );

      final decrypted = BackupCipher.decryptAes256Gcm(
        key: key,
        nonce: iv,
        ciphertext: encrypted.ciphertext,
        authTag: encrypted.authTag,
        aad: aad,
      );
      expect(decrypted, equals(plaintext));
    });

    test('rejects tampered ciphertext, tag, or AAD with auth exception', () {
      final key = BackupCipher.generateRandomBytes(32);
      final iv = BackupCipher.generateRandomBytes(12);
      final plaintext = Uint8List.fromList(utf8.encode('Savoryx Ledger Data'));
      final aad = Uint8List.fromList(utf8.encode('SVRXBK01\x01'));

      final encrypted = BackupCipher.encryptAes256Gcm(
        key: key,
        nonce: iv,
        plaintext: plaintext,
        aad: aad,
      );

      final tamperedCipher = Uint8List.fromList(encrypted.ciphertext)
        ..[0] ^= 0x01;
      expect(
        () => BackupCipher.decryptAes256Gcm(
          key: key,
          nonce: iv,
          ciphertext: tamperedCipher,
          authTag: encrypted.authTag,
          aad: aad,
        ),
        throwsA(isA<BackupCipherAuthenticationException>()),
      );

      final tamperedTag = Uint8List.fromList(encrypted.authTag)..[15] ^= 0x80;
      expect(
        () => BackupCipher.decryptAes256Gcm(
          key: key,
          nonce: iv,
          ciphertext: encrypted.ciphertext,
          authTag: tamperedTag,
          aad: aad,
        ),
        throwsA(isA<BackupCipherAuthenticationException>()),
      );

      final tamperedAad = Uint8List.fromList(aad)..[8] = 0x00;
      expect(
        () => BackupCipher.decryptAes256Gcm(
          key: key,
          nonce: iv,
          ciphertext: encrypted.ciphertext,
          authTag: encrypted.authTag,
          aad: tamperedAad,
        ),
        throwsA(isA<BackupCipherAuthenticationException>()),
      );
    });
  });
}
