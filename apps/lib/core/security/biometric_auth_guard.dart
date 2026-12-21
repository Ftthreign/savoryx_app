import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:savoryx/core/security/device_credentials_storage.dart';
import 'package:savoryx/core/security/security_gateway.dart';

/// Immutable snapshot of the persisted App Lock configuration.
@immutable
class AppLockConfig {
  const AppLockConfig({
    required this.isEnabled,
    required this.useBiometric,
    required this.hasPinConfigured,
    required this.isBiometricAvailable,
  });

  final bool isEnabled;
  final bool useBiometric;
  final bool hasPinConfigured;
  final bool isBiometricAvailable;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AppLockConfig &&
            runtimeType == other.runtimeType &&
            isEnabled == other.isEnabled &&
            useBiometric == other.useBiometric &&
            hasPinConfigured == other.hasPinConfigured &&
            isBiometricAvailable == other.isBiometricAvailable;
  }

  @override
  int get hashCode => Object.hash(
        isEnabled,
        useBiometric,
        hasPinConfigured,
        isBiometricAvailable,
      );
}

/// Manages local App Lock credentials (SHA-256 salted 6-digit PIN), OS
/// biometric prompt delegation, and the 60-second background inactivity timeout.
class BiometricAuthGuard {
  BiometricAuthGuard({
    KeyValueSecureStore? store,
    SecurityGateway? gateway,
    DateTime Function()? clock,
    this.lockTimeout = defaultLockTimeout,
  })  : _store = store ?? FlutterSecureStorageAdapter(),
        _gateway = gateway ?? const MethodChannelSecurityGateway(),
        _clock = clock ?? DateTime.now;

  static const int pinLength = 6;
  static const Duration defaultLockTimeout = Duration(seconds: 60);

  static const String keyAppLockEnabled = 'savoryx_app_lock_enabled';
  static const String keyBiometricEnabled = 'savoryx_app_lock_biometric_enabled';
  static const String keyPinHash = 'savoryx_app_lock_pin_hash';

  static final RegExp _pinRegex = RegExp(r'^\d{6}$');

  final KeyValueSecureStore _store;
  final SecurityGateway _gateway;
  final DateTime Function() _clock;
  final Duration lockTimeout;

  DateTime? _lastBackgroundedAt;

  /// Validates that [pin] consists of exactly 6 ASCII digits.
  static bool isValidPinFormat(String pin) => _pinRegex.hasMatch(pin);

  /// Generates a cryptographically secure 128-bit hex salt (32 hex chars).
  static String generateSaltHex([Random? random]) {
    final rng = random ?? Random.secure();
    final buffer = StringBuffer();
    for (var i = 0; i < 16; i++) {
      buffer.write(rng.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  /// Computes a salted SHA-256 hex digest for [pin]. Never stores plaintext.
  static String hashPin(String pin, {required String saltHex}) {
    final payload = utf8.encode('$saltHex:$pin');
    return sha256.convert(payload).toString();
  }

  /// Constant-time string comparison to avoid timing side-channels.
  static bool constantTimeEquals(String a, String b) {
    final aUnits = a.codeUnits;
    final bUnits = b.codeUnits;
    if (aUnits.length != bUnits.length) {
      return false;
    }
    var diff = 0;
    for (var i = 0; i < aUnits.length; i++) {
      diff |= aUnits[i] ^ bUnits[i];
    }
    return diff == 0;
  }

  Future<AppLockConfig> readConfig() async {
    final results = await Future.wait<String?>(<Future<String?>>[
      _store.read(key: keyAppLockEnabled),
      _store.read(key: keyBiometricEnabled),
      _store.read(key: keyPinHash),
    ]);
    final isBiometricAvailable = await _gateway.canAuthenticateBiometric();

    final storedHash = results[2]?.trim() ?? '';
    final hasPin = _parseStoredDigest(storedHash) != null;
    final isEnabled = results[0] == 'true' && hasPin;
    final useBiometric = results[1] == 'true' && isBiometricAvailable;

    return AppLockConfig(
      isEnabled: isEnabled,
      useBiometric: useBiometric,
      hasPinConfigured: hasPin,
      isBiometricAvailable: isBiometricAvailable,
    );
  }

  /// Persists a new salted SHA-256 PIN digest and enables App Lock.
  Future<void> enableLockWithPin({
    required String pin,
    required bool useBiometric,
  }) async {
    if (!isValidPinFormat(pin)) {
      throw ArgumentError.value(
        pin,
        'pin',
        'PIN must be exactly $pinLength numeric digits.',
      );
    }

    final saltHex = generateSaltHex();
    final digest = hashPin(pin, saltHex: saltHex);
    final storedRecord = '$saltHex:$digest';

    await Future.wait<void>(<Future<void>>[
      _store.write(key: keyPinHash, value: storedRecord),
      _store.write(key: keyAppLockEnabled, value: 'true'),
      _store.write(
        key: keyBiometricEnabled,
        value: useBiometric ? 'true' : 'false',
      ),
    ]);
  }

  Future<void> updateBiometricPreference(bool enabled) async {
    await _store.write(
      key: keyBiometricEnabled,
      value: enabled ? 'true' : 'false',
    );
  }

  Future<void> disableLock() async {
    clearBackgroundTimestamp();
    await Future.wait<void>(<Future<void>>[
      _store.delete(key: keyAppLockEnabled),
      _store.delete(key: keyBiometricEnabled),
      _store.delete(key: keyPinHash),
    ]);
  }

  /// Verifies [pin] against the stored salted SHA-256 hash.
  Future<bool> verifyPin(String pin) async {
    if (!isValidPinFormat(pin)) {
      return false;
    }
    final raw = await _store.read(key: keyPinHash);
    final parsed = _parseStoredDigest(raw?.trim() ?? '');
    if (parsed == null) {
      return false;
    }
    final candidateHash = hashPin(pin, saltHex: parsed.$1);
    return constantTimeEquals(candidateHash, parsed.$2);
  }

  /// Invokes the OS biometric prompt via [SecurityGateway].
  Future<bool> authenticateWithBiometric({
    String title = 'Buka Kunci Savoryx',
    String subtitle = 'Verifikasi identitas untuk mengakses data finansial Anda',
    String negativeButtonText = 'Gunakan PIN',
  }) {
    return _gateway.authenticateBiometric(
      title: title,
      subtitle: subtitle,
      negativeButtonText: negativeButtonText,
    );
  }

  /// Records the UTC timestamp when the app moved into the background.
  void recordBackgrounded() {
    _lastBackgroundedAt = _clock().toUtc();
  }

  /// Clears any pending background timestamp (e.g. after unlocking).
  void clearBackgroundTimestamp() {
    _lastBackgroundedAt = null;
  }

  /// Returns true when the app remained in the background for at least
  /// [lockTimeout] (default 60 seconds).
  bool shouldLockOnResume() {
    final pausedAt = _lastBackgroundedAt;
    if (pausedAt == null) {
      return false;
    }
    final elapsed = _clock().toUtc().difference(pausedAt);
    return elapsed >= lockTimeout;
  }

  (String, String)? _parseStoredDigest(String raw) {
    final parts = raw.split(':');
    if (parts.length != 2) {
      return null;
    }
    final salt = parts[0];
    final hash = parts[1];
    if (salt.length != 32 || hash.length != 64) {
      return null;
    }
    return (salt, hash);
  }
}
