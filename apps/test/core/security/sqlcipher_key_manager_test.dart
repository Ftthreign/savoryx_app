import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/security/device_credentials_storage.dart';
import 'package:savoryx/core/security/sqlcipher_key_manager.dart';

class _InMemorySecureStore implements KeyValueSecureStore {
  final Map<String, String> values = <String, String>{};

  @override
  Future<void> write({required String key, required String value}) async {
    values[key] = value;
  }

  @override
  Future<String?> read({required String key}) async => values[key];

  @override
  Future<void> delete({required String key}) async => values.remove(key);
}

void main() {
  group('SqlCipherKeyManager Security & Keystore Tests (Task #112)', () {
    test('generates a 256-bit hex key once and returns the exact same key across sessions',
        () async {
      final store = _InMemorySecureStore();
      final manager = SqlCipherKeyManager(store: store);

      final firstKey = await manager.getOrCreateKeyHex();
      final secondKey = await manager.getOrCreateKeyHex();
      final viaCredentialsStorage =
          await DeviceCredentialsStorage(store: store).getOrCreateDatabaseKeyHex();

      expect(SqlCipherKeyManager.isValidHexKey(firstKey), isTrue);
      expect(firstKey.length, equals(64));
      expect(secondKey, equals(firstKey));
      expect(viaCredentialsStorage, equals(firstKey));
    });

    test('fails closed when stored key is corrupted or weak (never falls back to plaintext)',
        () async {
      final store = _InMemorySecureStore();
      store.values[SqlCipherKeyManager.keyDbEncryptionKey] = 'not-a-valid-key';

      final manager = SqlCipherKeyManager(store: store);
      await expectLater(manager.getOrCreateKeyHex, throwsStateError);

      store.values[SqlCipherKeyManager.keyDbEncryptionKey] = '0' * 64;
      await expectLater(manager.getOrCreateKeyHex, throwsStateError);
    });

    test('builds hardened SQLCipher PRAGMA statements and rejects malformed keys',
        () {
      final validKey = SqlCipherKeyManager.generateSecureKeyHex();
      final pragmas = SqlCipherKeyManager.buildPragmaStatements(validKey);

      expect(pragmas, contains("PRAGMA key = \"x'$validKey'\";"));
      expect(pragmas, contains('PRAGMA cipher_compatibility = 4;'));
      expect(pragmas, contains('PRAGMA cipher_memory_security = ON;'));
      expect(pragmas, contains('PRAGMA foreign_keys = ON;'));
      expect(pragmas, contains('PRAGMA journal_mode = WAL;'));

      expect(
        () => SqlCipherKeyManager.buildPragmaStatements('abc123'),
        throwsArgumentError,
      );
    });

    test('rotates key atomically and preserves previous key if rekey SQL fails',
        () async {
      final store = _InMemorySecureStore();
      final manager = SqlCipherKeyManager(store: store);
      final originalKey = await manager.getOrCreateKeyHex();

      // Simulate DB rekey error -> original key must remain untouched.
      await expectLater(
        () => manager.rotateKey(
          applyRekey: (_) async => throw Exception('disk full'),
        ),
        throwsException,
      );
      expect(await manager.getOrCreateKeyHex(), equals(originalKey));

      // Successful rekey updates secure storage.
      String? executedSql;
      final rotatedKey = await manager.rotateKey(
        applyRekey: (sql) async {
          executedSql = sql;
        },
      );

      expect(rotatedKey, isNot(equals(originalKey)));
      expect(executedSql, equals("PRAGMA rekey = \"x'$rotatedKey'\";"));
      expect(await manager.getOrCreateKeyHex(), equals(rotatedKey));
    });

    test('detects plaintext SQLite 3 file headers vs encrypted SQLCipher headers',
        () {
      final plaintextHeader = ascii.encode('SQLite format 3\u0000extra');
      final encryptedHeader = List<int>.generate(32, (i) => (i * 37 + 11) & 0xFF);

      expect(
        SqlCipherKeyManager.isPlaintextSqliteHeader(plaintextHeader),
        isTrue,
      );
      expect(
        SqlCipherKeyManager.isPlaintextSqliteHeader(encryptedHeader),
        isFalse,
      );
      expect(
        SqlCipherKeyManager.isPlaintextSqliteHeader(const <int>[1, 2, 3]),
        isFalse,
      );
    });
  });
}
