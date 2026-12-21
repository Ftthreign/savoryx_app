import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:savoryx/core/security/backup_cipher.dart';

/// Thrown when a `.svrxbk` binary stream has an invalid magic header, truncated
/// layout, or unsupported encryption flag.
class SvrxbkFormatException implements Exception {
  const SvrxbkFormatException(this.message);

  final String message;

  @override
  String toString() => 'SvrxbkFormatException: $message';
}

/// Thrown when decoding an encrypted (`0x01`) `.svrxbk` file fails due to a
/// missing passphrase, wrong passphrase, or tampered ciphertext/header.
class SvrxbkAuthenticationException implements Exception {
  const SvrxbkAuthenticationException(this.message);

  final String message;

  @override
  String toString() => 'SvrxbkAuthenticationException: $message';
}

/// Parsed 53-byte fixed binary header of a `.svrxbk` backup container.
class SvrxbkHeader {
  const SvrxbkHeader({
    required this.magic,
    required this.encryptionFlag,
    required this.salt,
    required this.nonce,
    required this.authTag,
  });

  final String magic;
  final int encryptionFlag;
  final Uint8List salt;
  final Uint8List nonce;
  final Uint8List authTag;

  bool get isEncrypted => encryptionFlag == SvrxbkCodec.flagEncrypted;
}

/// Result of decoding a `.svrxbk` binary archive.
class SvrxbkDecodedPayload {
  const SvrxbkDecodedPayload({
    required this.header,
    required this.jsonPayload,
  });

  final SvrxbkHeader header;
  final String jsonPayload;
}

/// Pure-Dart binary codec for the Savoryx `.svrxbk` backup format.
///
/// Binary layout (53-byte header + variable payload):
/// - Byte `0..7`   (8 bytes):  ASCII magic `"SVRXBK01"`
/// - Byte `8`      (1 byte):   Encryption flag (`0x00` Plain GZip, `0x01` AES-256-GCM)
/// - Byte `9..24`  (16 bytes): PBKDF2-HMAC-SHA256 Salt (`0x00` * 16 when unencrypted)
/// - Byte `25..36` (12 bytes): AES-256-GCM Nonce/IV (`0x00` * 12 when unencrypted)
/// - Byte `37..52` (16 bytes): AES-256-GCM Auth Tag / MAC (`0x00` * 16 when unencrypted)
/// - Byte `53..N`  (>=1 byte): GZip-compressed UTF-8 JSON (or AES-256-GCM ciphertext)
class SvrxbkCodec {
  const SvrxbkCodec._();

  static const String magicAscii = 'SVRXBK01';
  static const List<int> magicBytes = <int>[
    0x53, 0x56, 0x52, 0x58, 0x42, 0x4B, 0x30, 0x31,
  ];

  static const int flagPlainGzip = 0x00;
  static const int flagEncrypted = 0x01;

  static const int magicOffset = 0;
  static const int flagOffset = 8;
  static const int saltOffset = 9;
  static const int nonceOffset = 25;
  static const int authTagOffset = 37;
  static const int headerLength = 53;
  static const int minimumFileLength = headerLength + 1;

  /// Synchronously parses and validates the 53-byte header without decrypting
  /// or decompressing the payload.
  static SvrxbkHeader inspectHeader(Uint8List bytes) {
    if (bytes.length < minimumFileLength) {
      throw SvrxbkFormatException(
        'Backup file too small (${bytes.length} bytes; minimum $minimumFileLength bytes).',
      );
    }

    for (var i = 0; i < magicBytes.length; i++) {
      if (bytes[magicOffset + i] != magicBytes[i]) {
        throw const SvrxbkFormatException(
          'Invalid magic header: expected ASCII "SVRXBK01".',
        );
      }
    }

    final flag = bytes[flagOffset];
    if (flag != flagPlainGzip && flag != flagEncrypted) {
      throw SvrxbkFormatException(
        'Unsupported encryption flag: 0x${flag.toRadixString(16).padLeft(2, '0')}.',
      );
    }

    return SvrxbkHeader(
      magic: magicAscii,
      encryptionFlag: flag,
      salt: Uint8List.fromList(bytes.sublist(saltOffset, nonceOffset)),
      nonce: Uint8List.fromList(bytes.sublist(nonceOffset, authTagOffset)),
      authTag: Uint8List.fromList(bytes.sublist(authTagOffset, headerLength)),
    );
  }

  /// Encodes [jsonPayload] into a `.svrxbk` binary container on a background
  /// isolate (`Isolate.run`) to preserve 60 FPS UI responsiveness.
  static Future<Uint8List> encode({
    required String jsonPayload,
    required bool encrypt,
    String? passphrase,
    int pbkdf2Iterations = BackupCipher.defaultPbkdf2Iterations,
  }) {
    if (encrypt && (passphrase == null || passphrase.isEmpty)) {
      throw ArgumentError.value(
        passphrase,
        'passphrase',
        'Passphrase is required when encrypt is true.',
      );
    }

    return Isolate.run<Uint8List>(
      () => _encodeSync(
        jsonPayload: jsonPayload,
        encrypt: encrypt,
        passphrase: passphrase,
        pbkdf2Iterations: pbkdf2Iterations,
      ),
    );
  }

  /// Decodes a `.svrxbk` binary container on a background isolate (`Isolate.run`).
  static Future<SvrxbkDecodedPayload> decode({
    required Uint8List bytes,
    String? passphrase,
    int pbkdf2Iterations = BackupCipher.defaultPbkdf2Iterations,
  }) {
    // Validate header upfront on caller isolate for immediate feedback.
    inspectHeader(bytes);
    final bytesCopy = Uint8List.fromList(bytes);

    return Isolate.run<SvrxbkDecodedPayload>(
      () => _decodeSync(
        bytes: bytesCopy,
        passphrase: passphrase,
        pbkdf2Iterations: pbkdf2Iterations,
      ),
    );
  }

  static Uint8List _encodeSync({
    required String jsonPayload,
    required bool encrypt,
    String? passphrase,
    required int pbkdf2Iterations,
  }) {
    final utf8Bytes = utf8.encode(jsonPayload);
    final gzipBytes = Uint8List.fromList(GZipCodec().encode(utf8Bytes));

    if (!encrypt) {
      final out = Uint8List(headerLength + gzipBytes.length);
      out.setRange(magicOffset, flagOffset, magicBytes);
      out[flagOffset] = flagPlainGzip;
      // Bytes 9..52 remain zero-initialized for unencrypted mode.
      out.setRange(headerLength, out.length, gzipBytes);
      return out;
    }

    final secret = passphrase ?? '';
    final salt = BackupCipher.generateRandomBytes(BackupCipher.saltLength);
    final nonce = BackupCipher.generateRandomBytes(BackupCipher.nonceLength);
    final key = BackupCipher.deriveKeyPbkdf2(
      passphrase: secret,
      salt: salt,
      iterations: pbkdf2Iterations,
    );

    // Bind first 9 header bytes (magic + flag) as AAD to prevent flag downgrade attacks.
    final aad = Uint8List(9)
      ..setRange(0, 8, magicBytes)
      ..[8] = flagEncrypted;

    final encrypted = BackupCipher.encryptAes256Gcm(
      key: key,
      nonce: nonce,
      plaintext: gzipBytes,
      aad: aad,
    );

    final out = Uint8List(headerLength + encrypted.ciphertext.length);
    out.setRange(magicOffset, flagOffset, magicBytes);
    out[flagOffset] = flagEncrypted;
    out.setRange(saltOffset, nonceOffset, salt);
    out.setRange(nonceOffset, authTagOffset, nonce);
    out.setRange(authTagOffset, headerLength, encrypted.authTag);
    out.setRange(headerLength, out.length, encrypted.ciphertext);
    return out;
  }

  static SvrxbkDecodedPayload _decodeSync({
    required Uint8List bytes,
    String? passphrase,
    required int pbkdf2Iterations,
  }) {
    final header = inspectHeader(bytes);
    final payloadBytes = Uint8List.sublistView(bytes, headerLength);

    late final Uint8List compressedBytes;
    if (!header.isEncrypted) {
      compressedBytes = payloadBytes;
    } else {
      final secret = passphrase ?? '';
      if (secret.isEmpty) {
        throw const SvrxbkAuthenticationException(
          'Passphrase is required to decrypt an encrypted .svrxbk backup.',
        );
      }

      final key = BackupCipher.deriveKeyPbkdf2(
        passphrase: secret,
        salt: header.salt,
        iterations: pbkdf2Iterations,
      );
      final aad = Uint8List(9)
        ..setRange(0, 8, magicBytes)
        ..[8] = header.encryptionFlag;

      try {
        compressedBytes = BackupCipher.decryptAes256Gcm(
          key: key,
          nonce: header.nonce,
          ciphertext: payloadBytes,
          authTag: header.authTag,
          aad: aad,
        );
      } on BackupCipherAuthenticationException catch (e) {
        throw SvrxbkAuthenticationException(e.message);
      }
    }

    try {
      final decompressed = GZipCodec().decode(compressedBytes);
      final jsonString = utf8.decode(decompressed);
      return SvrxbkDecodedPayload(header: header, jsonPayload: jsonString);
    } catch (e) {
      throw SvrxbkFormatException(
        'Failed to decompress or decode UTF-8 backup payload: $e',
      );
    }
  }
}
