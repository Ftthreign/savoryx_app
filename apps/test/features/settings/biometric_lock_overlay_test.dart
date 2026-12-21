import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/security/biometric_auth_guard.dart';
import 'package:savoryx/core/security/device_credentials_storage.dart';
import 'package:savoryx/core/security/security_gateway.dart';
import 'package:savoryx/features/settings/presentation/bloc/app_lock_cubit.dart';
import 'package:savoryx/features/settings/presentation/widgets/biometric_lock_overlay.dart';

class _InMemoryStore implements KeyValueSecureStore {
  final Map<String, String> data = <String, String>{};

  @override
  Future<void> delete({required String key}) async => data.remove(key);

  @override
  Future<String?> read({required String key}) async => data[key];

  @override
  Future<void> write({required String key, required String value}) async {
    data[key] = value;
  }
}

class _StubSecurityGateway implements SecurityGateway {
  _StubSecurityGateway({
    this.available = true,
    this.result = true,
  });

  final bool available;
  bool result;

  @override
  Future<bool> canAuthenticateBiometric() async => available;

  @override
  Future<bool> authenticateBiometric({
    required String title,
    required String subtitle,
    String negativeButtonText = 'Gunakan PIN',
  }) async =>
      result;

  @override
  Future<bool> setFlagSecure(bool enabled) async => true;

  @override
  Future<bool> isFlagSecureEnabled() async => true;
}

void main() {
  Future<void> tapPin(WidgetTester tester, String pin) async {
    for (final rune in pin.runes) {
      final digit = String.fromCharCode(rune);
      await tester.tap(find.byKey(ValueKey<String>('app_lock_key_$digit')));
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  group('BiometricLockOverlay', () {
    testWidgets('unlocks via 6-digit PIN fallback and shows error on wrong PIN',
        (WidgetTester tester) async {
      final store = _InMemoryStore();
      final guard = BiometricAuthGuard(
        store: store,
        gateway: _StubSecurityGateway(available: false, result: false),
      );
      await guard.enableLockWithPin(pin: '147258', useBiometric: false);

      final cubit = AppLockCubit(authGuard: guard);
      await cubit.initialize();

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<AppLockCubit>.value(
            value: cubit,
            child: const BiometricLockOverlay(
              autoPromptBiometric: false,
              child: Scaffold(body: Text('Savoryx Protected Home')),
            ),
          ),
        ),
      );

      expect(
        find.byKey(const ValueKey<String>('biometric_lock_overlay')),
        findsOneWidget,
      );

      // Wrong PIN keeps lock active and renders error text
      await tapPin(tester, '999999');
      expect(
        find.byKey(const ValueKey<String>('app_lock_error_text')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('biometric_lock_overlay')),
        findsOneWidget,
      );

      // Correct PIN unlocks overlay
      await tapPin(tester, '147258');
      expect(
        find.byKey(const ValueKey<String>('biometric_lock_overlay')),
        findsNothing,
      );
      expect(find.text('Savoryx Protected Home'), findsOneWidget);

      await cubit.close();
    });

    testWidgets(
        'unlocks via biometric button and re-locks after 60s background timeout',
        (WidgetTester tester) async {
      var now = DateTime.utc(2026, 12, 21, 12, 0, 0);
      final store = _InMemoryStore();
      final gateway = _StubSecurityGateway(available: true, result: true);
      final guard = BiometricAuthGuard(
        store: store,
        gateway: gateway,
        clock: () => now,
      );
      await guard.enableLockWithPin(pin: '654321', useBiometric: true);

      final cubit = AppLockCubit(authGuard: guard);
      await cubit.initialize();

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<AppLockCubit>.value(
            value: cubit,
            child: const BiometricLockOverlay(
              autoPromptBiometric: false,
              child: Scaffold(body: Text('Savoryx Protected Home')),
            ),
          ),
        ),
      );

      expect(
        find.byKey(const ValueKey<String>('app_lock_biometric_button')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('app_lock_biometric_button')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('biometric_lock_overlay')),
        findsNothing,
      );

      // 30s pause should NOT re-lock
      cubit.onAppPaused();
      now = now.add(const Duration(seconds: 30));
      cubit.onAppResumed();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('biometric_lock_overlay')),
        findsNothing,
      );

      // 60s pause MUST re-lock
      cubit.onAppPaused();
      now = now.add(const Duration(seconds: 60));
      cubit.onAppResumed();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('biometric_lock_overlay')),
        findsOneWidget,
      );

      await cubit.close();
    });
  });
}
