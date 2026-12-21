import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/security/device_credentials_storage.dart';
import 'package:savoryx/core/security/privacy_protection.dart';
import 'package:savoryx/core/security/security_gateway.dart';

class _InMemoryStore implements KeyValueSecureStore {
  final Map<String, String> values = <String, String>{};

  @override
  Future<void> delete({required String key}) async => values.remove(key);

  @override
  Future<String?> read({required String key}) async => values[key];

  @override
  Future<void> write({required String key, required String value}) async {
    values[key] = value;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PrivacyProtectionController & MethodChannel FLAG_SECURE', () {
    const channel = MethodChannel(MethodChannelSecurityGateway.channelName);
    final recordedCalls = <MethodCall>[];

    setUp(() {
      recordedCalls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        recordedCalls.add(call);
        if (call.method == 'setFlagSecure') {
          return true;
        }
        if (call.method == 'isFlagSecureEnabled') {
          return true;
        }
        return false;
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('defaults to FLAG_SECURE enabled and syncs toggles over MethodChannel',
        () async {
      final store = _InMemoryStore();
      final controller = PrivacyProtectionController(
        store: store,
        gateway: const MethodChannelSecurityGateway(),
      );

      await controller.initialize();
      expect(controller.isInitialized, isTrue);
      expect(controller.isScreenProtectionEnabled, isTrue);
      expect(recordedCalls.length, equals(1));
      expect(recordedCalls.first.method, equals('setFlagSecure'));
      expect(
        recordedCalls.first.arguments,
        equals(<String, bool>{'enabled': true}),
      );

      await controller.setScreenProtectionEnabled(false);
      expect(controller.isScreenProtectionEnabled, isFalse);
      expect(
        store.values[PrivacyProtectionController.keyFlagSecureEnabled],
        equals('false'),
      );
      expect(
        recordedCalls.last.arguments,
        equals(<String, bool>{'enabled': false}),
      );

      controller.dispose();
    });
  });

  group('AppPrivacyShieldOverlay', () {
    testWidgets(
        'shows privacy mask on inactive/paused and removes it on resumed',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AppPrivacyShieldOverlay(
            child: Scaffold(body: Text('Saldo Rahasia Rp 12.500.000')),
          ),
        ),
      );

      expect(
        find.byKey(const ValueKey<String>('app_switcher_privacy_mask')),
        findsNothing,
      );
      expect(find.text('Saldo Rahasia Rp 12.500.000'), findsOneWidget);

      // App loses focus (App Switcher / Recents)
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(
        find.byKey(const ValueKey<String>('app_switcher_privacy_mask')),
        findsOneWidget,
      );
      expect(find.text('Savoryx Protected'), findsOneWidget);

      // App resumes foreground focus
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(
        find.byKey(const ValueKey<String>('app_switcher_privacy_mask')),
        findsNothing,
      );
    });

    testWidgets(
        'suppresses privacy mask while OS biometric prompt is authenticating',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: AppPrivacyShieldOverlay(
            isSuppressed: () => true,
            child: const Scaffold(body: Text('Biometric Prompt Active')),
          ),
        ),
      );

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();

      expect(
        find.byKey(const ValueKey<String>('app_switcher_privacy_mask')),
        findsNothing,
      );
    });
  });
}
