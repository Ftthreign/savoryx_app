import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Thrown when AES-256-GCM authentication tag verification fails (wrong PIN,
/// corrupted ciphertext, or tampered header AAD).
class BackupCipherAuthenticationException implements Exception {
  const BackupCipherAuthenticationException(this.message);

  final String message;

  @override
  String toString() => 'BackupCipherAuthenticationException: $message';
}

/// Output of an AES-256-GCM encryption operation.
class AesGcmEncryptedData {
  const AesGcmEncryptedData({
    required this.ciphertext,
    required this.authTag,
  });

  final Uint8List ciphertext;
  final Uint8List authTag;
}

/// Pure-Dart, zero-native-dependency cryptographic engine implementing:
/// - PBKDF2-HMAC-SHA256 (RFC 2898) for passphrase-based 256-bit key derivation
/// - AES-256-GCM (FIPS 197 + NIST SP 800-38D) authenticated encryption
///
/// Designed to run inside `Isolate.run()` so UI frames stay smooth at 60 FPS
/// while adding 0 KB of native `.so` footprint to the Android APK.
class BackupCipher {
  const BackupCipher._();

  static const int keyLength = 32; // 256-bit
  static const int saltLength = 16; // 128-bit
  static const int nonceLength = 12; // 96-bit standard GCM IV
  static const int authTagLength = 16; // 128-bit GCM MAC
  static const int defaultPbkdf2Iterations = 100000;

  /// Generates [length] cryptographically secure random bytes.
  static Uint8List generateRandomBytes(int length, [Random? random]) {
    final rng = random ?? Random.secure();
    final out = Uint8List(length);
    for (var i = 0; i < length; i++) {
      out[i] = rng.nextInt(256);
    }
    return out;
  }

  /// Derives a [derivedKeyLength]-byte key using PBKDF2-HMAC-SHA256 (RFC 2898).
  static Uint8List deriveKeyPbkdf2({
    required String passphrase,
    required Uint8List salt,
    int iterations = defaultPbkdf2Iterations,
    int derivedKeyLength = keyLength,
  }) {
    if (passphrase.isEmpty) {
      throw ArgumentError.value(passphrase, 'passphrase', 'Must not be empty');
    }
    if (salt.isEmpty) {
      throw ArgumentError.value(salt, 'salt', 'Must not be empty');
    }
    if (iterations < 1) {
      throw ArgumentError.value(iterations, 'iterations', 'Must be >= 1');
    }
    if (derivedKeyLength < 1) {
      throw ArgumentError.value(
        derivedKeyLength,
        'derivedKeyLength',
        'Must be >= 1',
      );
    }

    final passwordBytes = Uint8List.fromList(utf8.encode(passphrase));
    final hmac = Hmac(sha256, passwordBytes);
    const hashLen = 32; // SHA-256 digest length
    final blockCount = (derivedKeyLength + hashLen - 1) ~/ hashLen;
    final output = Uint8List(blockCount * hashLen);

    final saltWithIndex = Uint8List(salt.length + 4)..setAll(0, salt);

    for (var blockIndex = 1; blockIndex <= blockCount; blockIndex++) {
      saltWithIndex[salt.length] = (blockIndex >> 24) & 0xff;
      saltWithIndex[salt.length + 1] = (blockIndex >> 16) & 0xff;
      saltWithIndex[salt.length + 2] = (blockIndex >> 8) & 0xff;
      saltWithIndex[salt.length + 3] = blockIndex & 0xff;

      var u = Uint8List.fromList(hmac.convert(saltWithIndex).bytes);
      final t = Uint8List.fromList(u);

      for (var iter = 1; iter < iterations; iter++) {
        u = Uint8List.fromList(hmac.convert(u).bytes);
        for (var j = 0; j < hashLen; j++) {
          t[j] ^= u[j];
        }
      }

      output.setRange((blockIndex - 1) * hashLen, blockIndex * hashLen, t);
    }

    return Uint8List.sublistView(output, 0, derivedKeyLength);
  }

  /// Encrypts [plaintext] using AES-256-GCM with 32-byte [key], 12-byte [nonce],
  /// and optional [aad] (Additional Authenticated Data).
  static AesGcmEncryptedData encryptAes256Gcm({
    required Uint8List key,
    required Uint8List nonce,
    required Uint8List plaintext,
    Uint8List? aad,
  }) {
    _validateKeyAndNonce(key, nonce);

    final roundKeys = _expandAes256Key(key);
    final hashSubkeyH = _aes256EncryptBlock(Uint8List(16), roundKeys);

    final j0 = Uint8List(16)
      ..setRange(0, 12, nonce)
      ..[15] = 1;

    final counter = Uint8List.fromList(j0);
    _incrementCounter32(counter);
    final ciphertext = _gctr(roundKeys, counter, plaintext);

    final effectiveAad = aad ?? Uint8List(0);
    final ghashResult = _ghash(hashSubkeyH, effectiveAad, ciphertext);
    final encryptedJ0 = _aes256EncryptBlock(j0, roundKeys);
    final authTag = Uint8List(16);
    for (var i = 0; i < 16; i++) {
      authTag[i] = ghashResult[i] ^ encryptedJ0[i];
    }

    return AesGcmEncryptedData(ciphertext: ciphertext, authTag: authTag);
  }

  /// Decrypts [ciphertext] using AES-256-GCM and verifies [authTag] in constant
  /// time. Throws [BackupCipherAuthenticationException] if verification fails.
  static Uint8List decryptAes256Gcm({
    required Uint8List key,
    required Uint8List nonce,
    required Uint8List ciphertext,
    required Uint8List authTag,
    Uint8List? aad,
  }) {
    _validateKeyAndNonce(key, nonce);
    if (authTag.length != authTagLength) {
      throw const BackupCipherAuthenticationException(
        'Invalid AES-GCM authentication tag length.',
      );
    }

    final roundKeys = _expandAes256Key(key);
    final hashSubkeyH = _aes256EncryptBlock(Uint8List(16), roundKeys);

    final j0 = Uint8List(16)
      ..setRange(0, 12, nonce)
      ..[15] = 1;

    final effectiveAad = aad ?? Uint8List(0);
    final ghashResult = _ghash(hashSubkeyH, effectiveAad, ciphertext);
    final encryptedJ0 = _aes256EncryptBlock(j0, roundKeys);
    final expectedTag = Uint8List(16);
    for (var i = 0; i < 16; i++) {
      expectedTag[i] = ghashResult[i] ^ encryptedJ0[i];
    }

    if (!constantTimeBytesEqual(expectedTag, authTag)) {
      throw const BackupCipherAuthenticationException(
        'AES-256-GCM authentication tag mismatch (wrong passphrase or corrupted payload).',
      );
    }

    final counter = Uint8List.fromList(j0);
    _incrementCounter32(counter);
    return _gctr(roundKeys, counter, ciphertext);
  }

  /// Constant-time byte slice equality check.
  static bool constantTimeBytesEqual(Uint8List a, Uint8List b) {
    if (a.length != b.length) {
      return false;
    }
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  static void _validateKeyAndNonce(Uint8List key, Uint8List nonce) {
    if (key.length != keyLength) {
      throw ArgumentError.value(
        key.length,
        'key',
        'AES-256 requires a 32-byte key.',
      );
    }
    if (nonce.length != nonceLength) {
      throw ArgumentError.value(
        nonce.length,
        'nonce',
        'AES-GCM requires a 12-byte nonce.',
      );
    }
  }

  static void _incrementCounter32(Uint8List counterBlock) {
    for (var i = 15; i >= 12; i--) {
      final incremented = (counterBlock[i] + 1) & 0xff;
      counterBlock[i] = incremented;
      if (incremented != 0) {
        break;
      }
    }
  }

  static Uint8List _gctr(
    Uint32List roundKeys,
    Uint8List initialCounter,
    Uint8List input,
  ) {
    if (input.isEmpty) {
      return Uint8List(0);
    }

    final output = Uint8List(input.length);
    final counter = Uint8List.fromList(initialCounter);
    var offset = 0;

    while (offset < input.length) {
      final keystream = _aes256EncryptBlock(counter, roundKeys);
      final remaining = input.length - offset;
      final blockLen = remaining < 16 ? remaining : 16;
      for (var i = 0; i < blockLen; i++) {
        output[offset + i] = input[offset + i] ^ keystream[i];
      }
      offset += blockLen;
      _incrementCounter32(counter);
    }

    return output;
  }

  static Uint8List _ghash(Uint8List h, Uint8List aad, Uint8List ciphertext) {
    final y = Uint8List(16);

    void processPadded(Uint8List data) {
      var offset = 0;
      while (offset < data.length) {
        final end = (offset + 16 <= data.length) ? offset + 16 : data.length;
        for (var i = 0; i < end - offset; i++) {
          y[i] ^= data[offset + i];
        }
        _gf128MultiplyInPlace(y, h);
        offset += 16;
      }
    }

    processPadded(aad);
    processPadded(ciphertext);

    // Append 64-bit big-endian bit lengths of AAD and Ciphertext
    final aadBits = aad.length * 8;
    final cipherBits = ciphertext.length * 8;
    final lenBlock = Uint8List(16);
    _writeUint64BigEndian(lenBlock, 0, aadBits);
    _writeUint64BigEndian(lenBlock, 8, cipherBits);
    for (var i = 0; i < 16; i++) {
      y[i] ^= lenBlock[i];
    }
    _gf128MultiplyInPlace(y, h);

    return y;
  }

  static void _writeUint64BigEndian(Uint8List target, int offset, int value) {
    // Handles values up to 2^53 safely in Dart VM & JS; backup payloads are <= 10 MB.
    var v = value;
    for (var i = 7; i >= 0; i--) {
      target[offset + i] = v & 0xff;
      v = v ~/ 256;
    }
  }

  /// GF(2^128) multiplication per NIST SP 800-38D Algorithm 1 (`x = x * y`).
  static void _gf128MultiplyInPlace(Uint8List x, Uint8List y) {
    final z = Uint8List(16);
    final v = Uint8List.fromList(y);

    for (var byteIndex = 0; byteIndex < 16; byteIndex++) {
      final xByte = x[byteIndex];
      for (var bit = 7; bit >= 0; bit--) {
        if (((xByte >> bit) & 1) != 0) {
          for (var i = 0; i < 16; i++) {
            z[i] ^= v[i];
          }
        }
        final lsbSet = (v[15] & 1) != 0;
        for (var i = 15; i > 0; i--) {
          v[i] = ((v[i] >> 1) | ((v[i - 1] & 1) << 7)) & 0xff;
        }
        v[0] = (v[0] >> 1) & 0xff;
        if (lsbSet) {
          v[0] ^= 0xe1;
        }
      }
    }

    x.setAll(0, z);
  }

  // --- FIPS 197 AES-256 Forward Block Cipher ---

  static const List<int> _sBox = <int>[
    0x63, 0x7c, 0x77, 0x7b, 0xf2, 0x6b, 0x6f, 0xc5, 0x30, 0x01, 0x67, 0x2b,
    0xfe, 0xd7, 0xab, 0x76, 0xca, 0x82, 0xc9, 0x7d, 0xfa, 0x59, 0x47, 0xf0,
    0xad, 0xd4, 0xa2, 0xaf, 0x9c, 0xa4, 0x72, 0xc0, 0xb7, 0xfd, 0x93, 0x26,
    0x36, 0x3f, 0xf7, 0xcc, 0x34, 0xa5, 0xe5, 0xf1, 0x71, 0xd8, 0x31, 0x15,
    0x04, 0xc7, 0x23, 0xc3, 0x18, 0x96, 0x05, 0x9a, 0x07, 0x12, 0x80, 0xe2,
    0xeb, 0x27, 0xb2, 0x75, 0x09, 0x83, 0x2c, 0x1a, 0x1b, 0x6e, 0x5a, 0xa0,
    0x52, 0x3b, 0xd6, 0xb3, 0x29, 0xe3, 0x2f, 0x84, 0x53, 0xd1, 0x00, 0xed,
    0x20, 0xfc, 0xb1, 0x5b, 0x6a, 0xcb, 0xbe, 0x39, 0x4a, 0x4c, 0x58, 0xcf,
    0xd0, 0xef, 0xaa, 0xfb, 0x43, 0x4d, 0x33, 0x85, 0x45, 0xf9, 0x02, 0x7f,
    0x50, 0x3c, 0x9f, 0xa8, 0x51, 0xa3, 0x40, 0x8f, 0x92, 0x9d, 0x38, 0xf5,
    0xbc, 0xb6, 0xda, 0x21, 0x10, 0xff, 0xf3, 0xd2, 0xcd, 0x0c, 0x13, 0xec,
    0x5f, 0x97, 0x44, 0x17, 0xc4, 0xa7, 0x7e, 0x3d, 0x64, 0x5d, 0x19, 0x73,
    0x60, 0x81, 0x4f, 0xdc, 0x22, 0x2a, 0x90, 0x88, 0x46, 0xee, 0xb8, 0x14,
    0xde, 0x5e, 0x0b, 0xdb, 0xe0, 0x32, 0x3a, 0x0a, 0x49, 0x06, 0x24, 0x5c,
    0xc2, 0xd3, 0xac, 0x62, 0x91, 0x95, 0xe4, 0x79, 0xe7, 0xc8, 0x37, 0x6d,
    0x8d, 0xd5, 0x4e, 0xa9, 0x6c, 0x56, 0xf4, 0xea, 0x65, 0x7a, 0xae, 0x08,
    0xba, 0x78, 0x25, 0x2e, 0x1c, 0xa6, 0xb4, 0xc6, 0xe8, 0xdd, 0x74, 0x1f,
    0x4b, 0xbd, 0x8b, 0x8a, 0x70, 0x3e, 0xb5, 0x66, 0x48, 0x03, 0xf6, 0x0e,
    0x61, 0x35, 0x57, 0xb9, 0x86, 0xc1, 0x1d, 0x9e, 0xe1, 0xf8, 0x98, 0x11,
    0x69, 0xd9, 0x8e, 0x94, 0x9b, 0x1e, 0x87, 0xe9, 0xce, 0x55, 0x28, 0xdf,
    0x8c, 0xa1, 0x89, 0x0d, 0xbf, 0xe6, 0x42, 0x68, 0x41, 0x99, 0x2d, 0x0f,
    0xb0, 0x54, 0xbb, 0x16,
  ];

  static const List<int> _rcon = <int>[
    0x00, 0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40,
  ];

  static Uint32List _expandAes256Key(Uint8List key) {
    const nk = 8; // 8 words for 256-bit key
    const nb = 4;
    const nr = 14; // 14 rounds for AES-256
    final w = Uint32List(nb * (nr + 1)); // 60 words

    for (var i = 0; i < nk; i++) {
      w[i] = (key[4 * i] << 24) |
          (key[4 * i + 1] << 16) |
          (key[4 * i + 2] << 8) |
          key[4 * i + 3];
    }

    for (var i = nk; i < w.length; i++) {
      var temp = w[i - 1];
      if (i % nk == 0) {
        temp = _subWord(_rotWord(temp)) ^ (_rcon[i ~/ nk] << 24);
      } else if (i % nk == 4) {
        temp = _subWord(temp);
      }
      w[i] = (w[i - nk] ^ temp) & 0xffffffff;
    }

    return w;
  }

  static int _rotWord(int word) =>
      (((word << 8) & 0xffffffff) | ((word >> 24) & 0xff)) & 0xffffffff;

  static int _subWord(int word) {
    return (_sBox[(word >> 24) & 0xff] << 24) |
        (_sBox[(word >> 16) & 0xff] << 16) |
        (_sBox[(word >> 8) & 0xff] << 8) |
        _sBox[word & 0xff];
  }

  static int _xtime(int a) => ((a << 1) ^ ((a & 0x80) != 0 ? 0x1b : 0)) & 0xff;

  static Uint8List _aes256EncryptBlock(Uint8List input, Uint32List w) {
    final s = Uint8List.fromList(input);

    void addRoundKey(int round) {
      final base = round * 4;
      for (var c = 0; c < 4; c++) {
        final word = w[base + c];
        s[4 * c] ^= (word >> 24) & 0xff;
        s[4 * c + 1] ^= (word >> 16) & 0xff;
        s[4 * c + 2] ^= (word >> 8) & 0xff;
        s[4 * c + 3] ^= word & 0xff;
      }
    }

    void subBytes() {
      for (var i = 0; i < 16; i++) {
        s[i] = _sBox[s[i]];
      }
    }

    void shiftRows() {
      // Row 1: shift left by 1
      final t1 = s[1];
      s[1] = s[5];
      s[5] = s[9];
      s[9] = s[13];
      s[13] = t1;

      // Row 2: shift left by 2
      final t2a = s[2];
      final t2b = s[6];
      s[2] = s[10];
      s[6] = s[14];
      s[10] = t2a;
      s[14] = t2b;

      // Row 3: shift left by 3 (= right by 1)
      final t3 = s[15];
      s[15] = s[11];
      s[11] = s[7];
      s[7] = s[3];
      s[3] = t3;
    }

    void mixColumns() {
      for (var c = 0; c < 4; c++) {
        final idx = 4 * c;
        final a0 = s[idx];
        final a1 = s[idx + 1];
        final a2 = s[idx + 2];
        final a3 = s[idx + 3];
        final t = a0 ^ a1 ^ a2 ^ a3;
        s[idx] = a0 ^ t ^ _xtime(a0 ^ a1);
        s[idx + 1] = a1 ^ t ^ _xtime(a1 ^ a2);
        s[idx + 2] = a2 ^ t ^ _xtime(a2 ^ a3);
        s[idx + 3] = a3 ^ t ^ _xtime(a3 ^ a0);
      }
    }

    addRoundKey(0);
    for (var round = 1; round <= 13; round++) {
      subBytes();
      shiftRows();
      mixColumns();
      addRoundKey(round);
    }
    subBytes();
    shiftRows();
    addRoundKey(14);

    return s;
  }
}
