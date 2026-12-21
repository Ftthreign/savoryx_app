import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/codec/svrxbk_codec.dart';

void main() {
  const sampleJson =
      '{"metadata":{"schema_version":7},"accounts":[{"id":"acc-1","balance":1250000}]}';

  group('SvrxbkCodec (SVRXBK01 53-byte Binary Container)', () {
    test('encodes and decodes plain GZip (0x00) backup on background isolate',
        () async {
      final encoded = await SvrxbkCodec.encode(
        jsonPayload: sampleJson,
        encrypt: false,
      );

      expect(encoded.length, greaterThanOrEqualTo(SvrxbkCodec.minimumFileLength));

      final header = SvrxbkCodec.inspectHeader(encoded);
      expect(header.magic, equals('SVRXBK01'));
      expect(header.encryptionFlag, equals(SvrxbkCodec.flagPlainGzip));
      expect(header.isEncrypted, isFalse);
      expect(header.salt.every((int b) => b == 0), isTrue);
      expect(header.nonce.every((int b) => b == 0), isTrue);
      expect(header.authTag.every((int b) => b == 0), isTrue);

      final decoded = await SvrxbkCodec.decode(bytes: encoded);
      expect(decoded.header.isEncrypted, isFalse);
      expect(decoded.jsonPayload, equals(sampleJson));
    });

    test('encodes and decodes AES-256-GCM (0x01) backup with passphrase',
        () async {
      final encoded = await SvrxbkCodec.encode(
        jsonPayload: sampleJson,
        encrypt: true,
        passphrase: 'Savoryx-Strong-PIN-987654',
        pbkdf2Iterations: 1000,
      );

      final header = SvrxbkCodec.inspectHeader(encoded);
      expect(header.magic, equals('SVRXBK01'));
      expect(header.encryptionFlag, equals(SvrxbkCodec.flagEncrypted));
      expect(header.isEncrypted, isTrue);
      expect(header.salt.any((int b) => b != 0), isTrue);
      expect(header.nonce.any((int b) => b != 0), isTrue);
      expect(header.authTag.any((int b) => b != 0), isTrue);

      // Plaintext JSON must never appear inside encrypted payload
      final payloadSlice = encoded.sublist(SvrxbkCodec.headerLength);
      expect(
        latin1.decode(payloadSlice, allowInvalid: true),
        isNot(contains('acc-1')),
      );

      final decoded = await SvrxbkCodec.decode(
        bytes: encoded,
        passphrase: 'Savoryx-Strong-PIN-987654',
        pbkdf2Iterations: 1000,
      );
      expect(decoded.header.isEncrypted, isTrue);
      expect(decoded.jsonPayload, equals(sampleJson));
    });

    test('rejects wrong or missing passphrase and tampered ciphertext on 0x01',
        () async {
      final encoded = await SvrxbkCodec.encode(
        jsonPayload: sampleJson,
        encrypt: true,
        passphrase: 'correct-pin-258096',
        pbkdf2Iterations: 1000,
      );

      await expectLater(
        () => SvrxbkCodec.decode(
          bytes: encoded,
          passphrase: 'wrong-pin-000000',
          pbkdf2Iterations: 1000,
        ),
        throwsA(isA<SvrxbkAuthenticationException>()),
      );

      await expectLater(
        () => SvrxbkCodec.decode(
          bytes: encoded,
          pbkdf2Iterations: 1000,
        ),
        throwsA(isA<SvrxbkAuthenticationException>()),
      );

      final tampered = Uint8List.fromList(encoded);
      tampered[SvrxbkCodec.headerLength] ^= 0xff;
      await expectLater(
        () => SvrxbkCodec.decode(
          bytes: tampered,
          passphrase: 'correct-pin-258096',
          pbkdf2Iterations: 1000,
        ),
        throwsA(isA<SvrxbkAuthenticationException>()),
      );
    });

    test('rejects corrupted magic header, unknown flag, and truncated files',
        () async {
      expect(
        () => SvrxbkCodec.inspectHeader(Uint8List(20)),
        throwsA(isA<SvrxbkFormatException>()),
      );

      final badMagic = Uint8List(64);
      badMagic.setRange(0, 8, utf8.encode('BADMAGIC'));
      expect(
        () => SvrxbkCodec.inspectHeader(badMagic),
        throwsA(isA<SvrxbkFormatException>()),
      );

      final badFlag = Uint8List(64);
      badFlag.setRange(0, 8, SvrxbkCodec.magicBytes);
      badFlag[8] = 0x09;
      expect(
        () => SvrxbkCodec.inspectHeader(badFlag),
        throwsA(isA<SvrxbkFormatException>()),
      );
    });
  });
}
