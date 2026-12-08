import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/features/notification_parser/data/datasources/notification_channel_bridge.dart';
import 'package:savoryx/features/notification_parser/data/models/bank_notification_event.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel methodChannel = MethodChannel(
    NotificationChannelBridgeImpl.methodChannelName,
  );
  const EventChannel eventChannel = EventChannel(
    NotificationChannelBridgeImpl.eventChannelName,
  );

  const NotificationChannelBridgeImpl bridge = NotificationChannelBridgeImpl();

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(methodChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(eventChannel, null);
  });

  group('NotificationChannelBridge', () {
    test('isNotificationPermissionGranted returns platform boolean and falls back safely',
        () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel, (MethodCall call) async {
        expect(call.method, 'isNotificationPermissionGranted');
        return true;
      });
      expect(await bridge.isNotificationPermissionGranted(), isTrue);

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel, (MethodCall call) async {
        return false;
      });
      expect(await bridge.isNotificationPermissionGranted(), isFalse);

      // Simulate non-Android / unattached plugin handler -> returns false instead of throwing
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel, null);
      expect(await bridge.isNotificationPermissionGranted(), isFalse);
    });

    test('openNotificationSettings invokes native method channel cleanly', () async {
      bool called = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel, (MethodCall call) async {
        expect(call.method, 'openNotificationSettings');
        called = true;
        return true;
      });

      final bool opened = await bridge.openNotificationSettings();
      expect(called, isTrue);
      expect(opened, isTrue);
    });

    test('watchNotifications streams Indonesian QRIS payloads without character loss and skips malformed events',
        () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockStreamHandler(
        eventChannel,
        MockStreamHandler.inline(
          onListen: (Object? args, MockStreamHandlerEventSink events) {
            // Malformed payload -> should be ignored without crashing stream
            events.success('invalid-frame');
            events.success(<String, Object?>{
              'packageName': 'id.bmri.livin',
              'title': 'Transaksi QRIS Berhasil',
              'text': 'Berhasil bayar QRIS Rp 45.500,00 di KOPI KENANGAN - GRAND INDONESIA',
              'postTime': 1765200000000,
            });
            events.endOfStream();
          },
        ),
      );

      final List<BankNotificationEvent> captured =
          await bridge.watchNotifications().toList();

      expect(captured, hasLength(1));
      expect(captured.first.packageName, 'id.bmri.livin');
      expect(captured.first.title, 'Transaksi QRIS Berhasil');
      expect(
        captured.first.text,
        'Berhasil bayar QRIS Rp 45.500,00 di KOPI KENANGAN - GRAND INDONESIA',
      );
      expect(captured.first.postTimeMs, 1765200000000);
      expect(captured.first.occurredAt.isUtc, isTrue);
    });
  });
}
