import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/core/error/failures.dart';
import 'package:savoryx/features/backup/data/datasources/cloud_backup_remote_datasource.dart';
import 'package:savoryx/features/backup/data/datasources/file_system_datasource.dart';
import 'package:savoryx/features/backup/data/datasources/local_db_dump_datasource.dart';
import 'package:savoryx/features/backup/data/datasources/local_db_restore_datasource.dart';
import 'package:savoryx/features/backup/data/models/backup_snapshot_model.dart';
import 'package:savoryx/features/backup/data/repositories/backup_repository_impl.dart';
import 'package:savoryx/features/backup/domain/entities/backup_config_entity.dart';
import 'package:savoryx/features/backup/domain/entities/backup_metadata_entity.dart';
import 'package:savoryx/features/backup/domain/entities/backup_snapshot_entity.dart';
import 'package:savoryx/features/backup/domain/repositories/backup_repository.dart';
import 'package:savoryx/features/backup/domain/usecases/create_local_backup_usecase.dart';
import 'package:savoryx/features/backup/domain/usecases/fetch_cloud_backups_usecase.dart';
import 'package:savoryx/features/backup/domain/usecases/restore_backup_usecase.dart';
import 'package:savoryx/features/backup/domain/usecases/sync_cloud_backup_usecase.dart';

class _FakeCloudBackupRemoteDataSource implements CloudBackupRemoteDataSource {
  final Map<String, Uint8List> storedBlobs = <String, Uint8List>{};
  final List<BackupSnapshotModel> snapshots = <BackupSnapshotModel>[];
  int uploadCalls = 0;
  bool tamperOnDownload = false;

  @override
  Future<BackupSnapshotModel> uploadSnapshot({
    required Uint8List bytes,
    required String fileName,
    required int schemaVersion,
    required String deviceHint,
  }) async {
    uploadCalls += 1;
    final id = 'snap-$uploadCalls';
    storedBlobs[id] = Uint8List.fromList(bytes);
    final model = BackupSnapshotModel(
      id: id,
      fileName: fileName,
      fileSizeBytes: bytes.length,
      schemaVersion: schemaVersion,
      checksumSha256: sha256.convert(bytes).toString(),
      deviceHint: deviceHint,
      createdAtUtc: DateTime.utc(2026, 12, 21, 12, 0, uploadCalls),
    );
    snapshots.insert(0, model);
    return model;
  }

  @override
  Future<List<BackupSnapshotModel>> listSnapshots() async =>
      List<BackupSnapshotModel>.unmodifiable(snapshots);

  @override
  Future<DownloadedCloudBackup> downloadSnapshot(String snapshotId) async {
    final original = storedBlobs[snapshotId]!;
    final serverSha = sha256.convert(original).toString();
    final payload = Uint8List.fromList(original);
    if (tamperOnDownload) {
      payload[payload.length - 1] ^= 0xff;
    }
    return DownloadedCloudBackup(
      bytes: payload,
      fileName: 'downloaded_$snapshotId.svrxbk',
      serverSha256: serverSha,
    );
  }

  @override
  Future<void> deleteSnapshot(String snapshotId) async {
    storedBlobs.remove(snapshotId);
    snapshots.removeWhere((BackupSnapshotModel s) => s.id == snapshotId);
  }
}

void main() {
  late AppDatabase db;
  late Directory tempDir;
  late _FakeCloudBackupRemoteDataSource fakeRemote;
  late BackupRepositoryImpl repository;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    tempDir = await Directory.systemTemp.createTemp('savoryx_repo_backup_test_');
    fakeRemote = _FakeCloudBackupRemoteDataSource();
    repository = BackupRepositoryImpl(
      dumpDataSource: LocalDbDumpDataSource(database: db),
      restoreDataSource: LocalDbRestoreDataSource(database: db),
      fileSystemDataSource: FileSystemDataSource(
        backupDirectoryProvider: () async => tempDir,
      ),
      remoteDataSource: fakeRemote,
      pbkdf2Iterations: 1000,
    );
    await db.select(db.localAccounts).get();
  });

  tearDown(() async {
    await db.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('BackupRepositoryImpl & Use Cases (Task #140)', () {
    test('CreateLocalBackupUseCase + RestoreBackupUseCase encrypted round-trip',
        () async {
      final now = DateTime.utc(2026, 12, 21, 11, 0, 0);
      final accounts = await db.select(db.localAccounts).get();
      final categories = await db.select(db.localCategories).get();
      await db.into(db.localTransactions).insert(
            LocalTransactionsCompanion.insert(
              id: 'tx-repo-1',
              accountId: accounts.first.id,
              categoryId: Value<String?>(categories.first.id),
              amount: BigInt.from(350000),
              baseAmount: BigInt.from(350000),
              type: 'EXPENSE',
              transactionTime: now,
              createdAt: now,
              updatedAt: now,
            ),
          );

      final createUseCase = CreateLocalBackupUseCase(repository);
      final restoreUseCase = RestoreBackupUseCase(repository);

      final createResult = await createUseCase(
        const BackupConfigEntity(
          mode: BackupMode.instantLocal,
          passphrase: 'pin-998877',
          deviceHint: 'Pixel 8',
        ),
      );
      expect(createResult, isA<BackupSuccess<BackupMetadataEntity>>());
      final created = (createResult as BackupSuccess<BackupMetadataEntity>).data;
      expect(created.isEncrypted, isTrue);
      expect(created.filePath, isNotNull);

      // Wrong PIN returns InvalidBackupPinFailure
      final wrongPin = await restoreUseCase(
        filePath: created.filePath!,
        passphrase: 'wrong-pin',
      );
      expect(wrongPin, isA<BackupFailureResult<BackupMetadataEntity>>());
      expect(
        (wrongPin as BackupFailureResult<BackupMetadataEntity>).failure,
        isA<InvalidBackupPinFailure>(),
      );

      // Wipe and restore with right PIN
      await db.delete(db.localTransactions).go();
      final restored = await restoreUseCase(
        filePath: created.filePath!,
        passphrase: 'pin-998877',
      );
      expect(restored, isA<BackupSuccess<BackupMetadataEntity>>());
      final txs = await db.select(db.localTransactions).get();
      expect(txs.length, equals(1));
      expect(txs.first.id, equals('tx-repo-1'));
    });

    test('Zero-Knowledge guard rejects uploading unencrypted (0x00) local file',
        () async {
      final createResult = await repository.createLocalBackup(
        const BackupConfigEntity(mode: BackupMode.instantLocal),
      );
      final plainFile =
          (createResult as BackupSuccess<BackupMetadataEntity>).data;
      expect(plainFile.isEncrypted, isFalse);

      final uploadResult = await repository.uploadEncryptedBackup(
        filePath: plainFile.filePath!,
        schemaVersion: 7,
        deviceHint: 'Pixel 8',
      );

      expect(uploadResult, isA<BackupFailureResult<BackupSnapshotEntity>>());
      expect(
        (uploadResult as BackupFailureResult<BackupSnapshotEntity>).failure,
        isA<CloudEncryptionRequiredFailure>(),
      );
      expect(fakeRemote.uploadCalls, equals(0));
    });

    test('SyncCloudBackupUseCase, FetchCloudBackupsUseCase, and SHA-256 download check',
        () async {
      final syncUseCase = SyncCloudBackupUseCase(
        localRepository: repository,
        cloudRepository: repository,
      );
      final fetchUseCase = FetchCloudBackupsUseCase(repository);

      final syncResult = await syncUseCase(
        passphrase: 'vault-passphrase-123',
        deviceHint: 'Pixel 8',
      );
      expect(syncResult, isA<BackupSuccess<BackupSnapshotEntity>>());
      final snapshot =
          (syncResult as BackupSuccess<BackupSnapshotEntity>).data;

      final listResult = await fetchUseCase();
      expect(listResult, isA<BackupSuccess<List<BackupSnapshotEntity>>>());
      expect(
        (listResult as BackupSuccess<List<BackupSnapshotEntity>>).data.length,
        equals(1),
      );

      // Clean download succeeds
      final dlOk = await repository.downloadCloudSnapshot(
        snapshotId: snapshot.id,
        expectedSha256: snapshot.checksumSha256,
      );
      expect(dlOk, isA<BackupSuccess<String>>());

      // Tampered download fails SHA-256 verification
      fakeRemote.tamperOnDownload = true;
      final dlTampered = await repository.downloadCloudSnapshot(
        snapshotId: snapshot.id,
        expectedSha256: snapshot.checksumSha256,
      );
      expect(dlTampered, isA<BackupFailureResult<String>>());
      expect(
        (dlTampered as BackupFailureResult<String>).failure,
        isA<CorruptedBackupFailure>(),
      );
    });
  });
}
