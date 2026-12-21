import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/features/backup/data/datasources/file_system_datasource.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late FileSystemDataSource dataSource;
  const exportChannel = MethodChannel(FileSystemDataSource.exportChannelName);
  const intentChannel =
      MethodChannel(FileSystemDataSource.backupIntentChannelName);

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('savoryx_fs_backup_test_');
    dataSource = FileSystemDataSource(
      backupDirectoryProvider: () async => tempDir,
      clock: () => DateTime.utc(2026, 12, 21, 10, 15, 30),
    );
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(exportChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(intentChannel, null);
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('FileSystemDataSource (Task #138)', () {
    test('writes, lists, reads, verifies SHA-256, and deletes .svrxbk files',
        () async {
      final sampleBytes = Uint8List.fromList(<int>[
        0x53, 0x56, 0x52, 0x58, 0x42, 0x4B, 0x30, 0x31, 0x00, 0x01, 0x02,
      ]);
      final expectedSha = sha256.convert(sampleBytes).toString();

      final written = await dataSource.writeBackupBytes(bytes: sampleBytes);
      expect(written.fileName, equals('savoryx_backup_20261221_101530.svrxbk'));
      expect(written.fileSizeBytes, equals(sampleBytes.length));
      expect(written.checksumSha256, equals(expectedSha));

      final readBack = await dataSource.readBackupBytes(written.filePath);
      expect(readBack, equals(sampleBytes));

      final listed = await dataSource.listLocalBackupFiles();
      expect(listed.length, equals(1));
      expect(listed.first.checksumSha256, equals(expectedSha));

      await dataSource.deleteBackupFile(written.filePath);
      expect(await dataSource.listLocalBackupFiles(), isEmpty);
    });

    test('sanitizes path traversal attempts in custom filenames', () async {
      final bytes = Uint8List.fromList(<int>[1, 2, 3, 4]);
      final info = await dataSource.writeBackupBytes(
        bytes: bytes,
        fileName: '../../evil_backup',
      );
      expect(info.filePath.startsWith(tempDir.path), isTrue);
      expect(info.fileName, equals('evil_backup.svrxbk'));
    });

    test('delegates shareBackupFile and pickBackupFileViaSaf over MethodChannel',
        () async {
      MethodCall? capturedShareCall;
      MethodCall? capturedSafCall;

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(exportChannel, (MethodCall call) async {
        capturedShareCall = call;
        return '/cache/exports/test.svrxbk';
      });
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(intentChannel, (MethodCall call) async {
        capturedSafCall = call;
        return '/cache/imports/picked.svrxbk';
      });

      final bytes = Uint8List.fromList(<int>[9, 8, 7, 6]);
      final written = await dataSource.writeBackupBytes(
        bytes: bytes,
        fileName: 'test.svrxbk',
      );

      final sharedPath = await dataSource.shareBackupFile(written.filePath);
      expect(sharedPath, equals('/cache/exports/test.svrxbk'));
      expect(capturedShareCall?.method, equals('shareFile'));
      final shareArgs = capturedShareCall?.arguments as Map<Object?, Object?>?;
      expect(shareArgs?['mimeType'], equals('application/x-savoryx-backup'));
      expect(shareArgs?['fileName'], equals('test.svrxbk'));

      final pickedPath = await dataSource.pickBackupFileViaSaf();
      expect(pickedPath, equals('/cache/imports/picked.svrxbk'));
      expect(capturedSafCall?.method, equals('pickBackupFile'));
    });
  });
}
