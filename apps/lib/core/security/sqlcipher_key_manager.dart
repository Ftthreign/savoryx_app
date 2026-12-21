import 'dart:convert';
import 'dart:math';

import 'package:savoryx/core/security/device_credentials_storage.dart';

/// Manages the 256-bit SQLCipher AES-256 database encryption key stored in
/// hardware-backed secure storage (Android Keystore / EncryptedSharedPreferences).
class SqlCipherKeyManager {
  SqlCipherKeyManager({KeyValueSecureStore? store})
      : _store = store ?? FlutterSecureStorageAdapter();

  static const String keyDbEncryptionKey =
      DeviceCredentialsStorage.keyDbEncryptionKey;
  static const int expectedHexLength = 64;
  static final RegExp _hex64Pattern = RegExp(r'^[0-9a-fA-F]{64}$');
  static final List<int> sqlitePlaintextHeaderBytes =
      ascii.encode('SQLite format 3\u0000');

  final KeyValueSecureStore _store;

  /// Validates that [candidate] is a 64-character hex string representing a non-trivial 256-bit key.
  static bool isValidHexKey(String? candidate) {
    if (candidate == null) {
      return false;
    }
    final String trimmed = candidate.trim().toLowerCase();
    if (!_hex64Pattern.hasMatch(trimmed)) {
      return false;
    }
    // Reject trivial all-identical character keys (e.g., all zeros).
    final int firstCodeUnit = trimmed.codeUnitAt(0);
    for (int i = 1; i < trimmed.length; i++) {
      if (trimmed.codeUnitAt(i) != firstCodeUnit) {
        return true;
      }
    }
    return false;
  }

  /// Generates a cryptographically secure 256-bit key encoded as 64 lowercase hex characters.
  static String generateSecureKeyHex({Random? random}) {
    final Random rng = random ?? Random.secure();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < 32; i++) {
      buffer.write(rng.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    final String generated = buffer.toString();
    if (!isValidHexKey(generated)) {
      throw StateError('Failed to generate a valid 256-bit SQLCipher key.');
    }
    return generated;
  }

  /// Returns true when the first 16 bytes match an unencrypted SQLite 3 database header.
  static bool isPlaintextSqliteHeader(List<int> headerBytes) {
    if (headerBytes.length < sqlitePlaintextHeaderBytes.length) {
      return false;
    }
    for (int i = 0; i < sqlitePlaintextHeaderBytes.length; i++) {
      if (headerBytes[i] != sqlitePlaintextHeaderBytes[i]) {
        return false;
      }
    }
    return true;
  }

  /// Builds the ordered SQLCipher AES-256 initialization PRAGMA statements.
  static List<String> buildPragmaStatements(String keyHex) {
    final String normalized = keyHex.trim().toLowerCase();
    if (!isValidHexKey(normalized)) {
      throw ArgumentError('SQLCipher key must be a valid 64-character hex key.');
    }
    return <String>[
      "PRAGMA key = \"x'$normalized'\";",
      'PRAGMA cipher_compatibility = 4;',
      'PRAGMA cipher_memory_security = ON;',
      'PRAGMA foreign_keys = ON;',
      'PRAGMA journal_mode = WAL;',
    ];
  }

  /// Builds a validated `PRAGMA rekey` statement for rotating the SQLCipher key.
  static String buildRekeyStatement(String newKeyHex) {
    final String normalized = newKeyHex.trim().toLowerCase();
    if (!isValidHexKey(normalized)) {
      throw ArgumentError('New SQLCipher key must be a valid 64-character hex key.');
    }
    return "PRAGMA rekey = \"x'$normalized'\";";
  }

  /// Retrieves the persisted 256-bit key or generates and stores one on first launch.
  /// Fails closed with [StateError] if an existing stored value is corrupted.
  Future<String> getOrCreateKeyHex() async {
    final String? rawExisting = await _store.read(key: keyDbEncryptionKey);
    if (rawExisting != null && rawExisting.trim().isNotEmpty) {
      final String normalized = rawExisting.trim().toLowerCase();
      if (!isValidHexKey(normalized)) {
        throw StateError(
          'Stored SQLCipher encryption key is corrupted or invalid. Refusing plaintext fallback.',
        );
      }
      return normalized;
    }

    final String generated = generateSecureKeyHex();
    await _store.write(key: keyDbEncryptionKey, value: generated);

    final String? verified = (await _store.read(key: keyDbEncryptionKey))?.trim().toLowerCase();
    if (verified != generated) {
      throw StateError('Failed to verify persisted SQLCipher key in secure storage.');
    }
    return generated;
  }

  /// Rotates the SQLCipher key safely: applies `PRAGMA rekey` via [applyRekey] first,
  /// then persists the new key to hardware secure storage only after rekey succeeds.
  Future<String> rotateKey({
    required Future<void> Function(String rekeySql) applyRekey,
    Random? random,
  }) async {
    final String nextKey = generateSecureKeyHex(random: random);
    final String rekeySql = buildRekeyStatement(nextKey);
    await applyRekey(rekeySql);
    await _store.write(key: keyDbEncryptionKey, value: nextKey);
    return nextKey;
  }
}
