import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/features/backup/data/datasources/backup_intent_datasource.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BackupIntentDataSource (Task #139)', () {
    const channel = MethodChannel(BackupIntentDataSource.channelName);

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('consumes initial .svrxbk path from Android intent once', () async {
      String? pending = '/cache/imports/savoryx_backup_20261221.svrxbk';
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        if (call.method == 'consumeInitialBackupFilePath') {
          final current = pending;
          pending = null;
          return current;
        }
        return null;
      });

      final dataSource = BackupIntentDataSource(channel: channel);
      expect(
        await dataSource.consumeInitialBackupFilePath(),
        equals('/cache/imports/savoryx_backup_20261221.svrxbk'),
      );
      expect(await dataSource.consumeInitialBackupFilePath(), isNull);
      await dataSource.dispose();
    });

    test('broadcasts live onBackupFileOpened events from native MainActivity',
        () async {
      final dataSource = BackupIntentDataSource(channel: channel);
      final received = <String>[];
      final sub = dataSource.watchIncomingBackupFilePaths().listen(received.add);

      const codec = StandardMethodCodec();
      final encodedCall = codec.encodeMethodCall(
        const MethodCall(
          'onBackupFileOpened',
          '/cache/imports/telegram_share.svrxbk',
        ),
      );
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
        BackupIntentDataSource.channelName,
        encodedCall,
        (_) {},
      );

      await Future<void>.delayed(Duration.zero);
      expect(received, equals(<String>['/cache/imports/telegram_share.svrxbk']));

      await sub.cancel();
      await dataSource.dispose();
    });

    test('safely returns null on MissingPluginException', () async {
      const missingChannel = MethodChannel('com.savoryx/backup_intent_missing');
      final dataSource = BackupIntentDataSource(channel: missingChannel);
      expect(await dataSource.consumeInitialBackupFilePath(), isNull);
      await dataSource.dispose();
    });
  });
}
