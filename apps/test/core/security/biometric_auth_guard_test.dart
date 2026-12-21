import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/security/biometric_auth_guard.dart';
import 'package:savoryx/core/security/device_credentials_storage.dart';
import 'package:savoryx/core/security/security_gateway.dart';

class _InMemorySecureStore implements KeyValueSecureStore {
  final Map<String, String> values = <String, String>{};

  @override
  Future<void> delete({required String key}) async {
    values.remove(key);
  }

  @override
  Future<String?> read({required String key}) async => values[key];

  @override
  Future<void> write({required String key, required String value}) async {
    values[key] = value;
  }
}

class _FakeSecurityGateway implements SecurityGateway {
  _FakeSecurityGateway({
    this.biometricAvailable = true,
    this.biometricResult = true,
  });

  bool biometricAvailable;
  bool biometricResult;
  int authenticateCalls = 0;

  @override
  Future<bool> canAuthenticateBiometric() async => biometricAvailable;

  @override
  Future<bool> authenticateBiometric({
    required String title,
    required String subtitle,
    String negativeButtonText = 'Gunakan PIN',
  }) async {
    authenticateCalls += 1;
    return biometricResult;
  }

  @override
  Future<bool> setFlagSecure(bool enabled) async => true;

  @override
  Future<bool> isFlagSecureEnabled() async => true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BiometricAuthGuard', () {
    test('stores salted SHA-256 PIN digest (never plaintext) and verifies PIN',
        () async {
      final store = _InMemorySecureStore();
      final gateway = _FakeSecurityGateway(biometricAvailable: true);
      final guard = BiometricAuthGuard(store: store, gateway: gateway);

      await guard.enableLockWithPin(pin: '258096', useBiometric: true);

      final rawStored = store.values[BiometricAuthGuard.keyPinHash];
      expect(rawStored, isNotNull);
      expect(rawStored, isNot(contains('258096')));
      expect(rawStored!.split(':').length, equals(2));

      expect(await guard.verifyPin('258096'), isTrue);
      expect(await guard.verifyPin('000000'), isFalse);
      expect(await guard.verifyPin('12345'), isFalse);

      final config = await guard.readConfig();
      expect(config.isEnabled, isTrue);
      expect(config.useBiometric, isTrue);
      expect(config.hasPinConfigured, isTrue);
      expect(config.isBiometricAvailable, isTrue);

      final rejectedGuard = BiometricAuthGuard(
        store: store,
        gateway: _FakeSecurityGateway(
          biometricAvailable: true,
          biometricResult: false,
        ),
      );
      expect(await guard.authenticateWithBiometric(), isTrue);
      expect(await rejectedGuard.authenticateWithBiometric(), isFalse);
    });

    test('rejects invalid PIN format on enableLockWithPin', () async {
      final guard = BiometricAuthGuard(
        store: _InMemorySecureStore(),
        gateway: _FakeSecurityGateway(),
      );

      await expectLater(
        () => guard.enableLockWithPin(pin: '12ab56', useBiometric: false),
        throwsArgumentError,
      );
      await expectLater(
        () => guard.enableLockWithPin(pin: '1234', useBiometric: false),
        throwsArgumentError,
      );
    });

    test('locks only when background duration reaches or exceeds 60 seconds',
        () {
      var now = DateTime.utc(2026, 12, 21, 10, 0, 0);
      final guard = BiometricAuthGuard(
        store: _InMemorySecureStore(),
        gateway: _FakeSecurityGateway(),
        clock: () => now,
      );

      expect(guard.shouldLockOnResume(), isFalse);

      guard.recordBackgrounded();
      now = now.add(const Duration(seconds: 59));
      expect(guard.shouldLockOnResume(), isFalse);

      now = now.add(const Duration(seconds: 1));
      expect(guard.shouldLockOnResume(), isTrue);

      guard.clearBackgroundTimestamp();
      expect(guard.shouldLockOnResume(), isFalse);
    });

    test('disableLock wipes stored PIN digest and disables lock config',
        () async {
      final store = _InMemorySecureStore();
      final guard = BiometricAuthGuard(
        store: store,
        gateway: _FakeSecurityGateway(),
      );

      await guard.enableLockWithPin(pin: '135790', useBiometric: true);
      await guard.disableLock();

      expect(store.values[BiometricAuthGuard.keyPinHash], isNull);
      final config = await guard.readConfig();
      expect(config.isEnabled, isFalse);
      expect(config.hasPinConfigured, isFalse);
    });

    test('MethodChannelSecurityGateway safely degrades on missing plugin',
        () async {
      const channel = MethodChannel('com.savoryx/security_missing_test');
      const gateway = MethodChannelSecurityGateway(channel: channel);

      expect(await gateway.canAuthenticateBiometric(), isFalse);
      expect(
        await gateway.authenticateBiometric(
          title: 'Test',
          subtitle: 'Subtitle',
        ),
        isFalse,
      );
    });
  });
}
