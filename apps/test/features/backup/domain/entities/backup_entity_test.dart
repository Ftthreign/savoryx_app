import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/error/failures.dart';
import 'package:savoryx/features/backup/domain/entities/backup_config_entity.dart';
import 'package:savoryx/features/backup/domain/entities/backup_metadata_entity.dart';
import 'package:savoryx/features/backup/domain/entities/backup_snapshot_entity.dart';
import 'package:savoryx/features/backup/domain/repositories/backup_repository.dart';

void main() {
  group('BackupMetadataEntity', () {
    test('enforces value equality, immutable tableCounts, and totalRecords',
        () {
      final createdAt = DateTime.utc(2026, 12, 21, 6, 0, 0);
      final sourceCounts = <String, int>{
        'local_accounts': 3,
        'local_transactions': 142,
        'local_vaults': 2,
      };

      final a = BackupMetadataEntity(
        schemaVersion: 7,
        createdAtUtc: createdAt,
        appVersion: '1.0.0+1',
        deviceHint: 'Pixel 8',
        tableCounts: sourceCounts,
        checksumSha256: 'abc123',
        fileSizeBytes: 8192,
        isEncrypted: true,
        fileName: 'savoryx_backup_20261221_060000.svrxbk',
        filePath: '/data/savoryx_backup_20261221_060000.svrxbk',
      );

      // Mutating original map must not affect entity
      sourceCounts['local_transactions'] = 999;
      expect(a.totalRecords, equals(147));
      expect(
        () => a.tableCounts['local_accounts'] = 50,
        throwsUnsupportedError,
      );

      final b = a.copyWith();
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));

      final modified = a.copyWith(isEncrypted: false);
      expect(modified, isNot(equals(a)));
      expect(modified.isEncrypted, isFalse);
    });
  });

  group('BackupConfigEntity', () {
    test('enforces encryption flag rules for instantLocal vs encryptedCloud',
        () {
      const plainLocal = BackupConfigEntity(mode: BackupMode.instantLocal);
      expect(plainLocal.shouldEncrypt, isFalse);
      expect(plainLocal.isMissingRequiredPassphrase, isFalse);

      const encryptedLocal = BackupConfigEntity(
        mode: BackupMode.instantLocal,
        passphrase: 'secret-pin',
      );
      expect(encryptedLocal.shouldEncrypt, isTrue);
      expect(encryptedLocal.isMissingRequiredPassphrase, isFalse);

      const missingCloudPin = BackupConfigEntity(
        mode: BackupMode.encryptedCloud,
      );
      expect(missingCloudPin.shouldEncrypt, isTrue);
      expect(missingCloudPin.isMissingRequiredPassphrase, isTrue);

      final validCloud = missingCloudPin.copyWith(passphrase: 'cloud-secret');
      expect(validCloud.shouldEncrypt, isTrue);
      expect(validCloud.isMissingRequiredPassphrase, isFalse);
    });
  });

  group('BackupSnapshotEntity & BackupResult & Failures', () {
    test('supports snapshot equality, copyWith, and BackupResult folding', () {
      final createdAt = DateTime.utc(2026, 12, 21, 7, 30, 0);
      final snap = BackupSnapshotEntity(
        id: 'snap-01',
        fileName: 'savoryx_backup_20261221.svrxbk',
        fileSizeBytes: 65536,
        schemaVersion: 7,
        checksumSha256: 'deadbeef',
        deviceHint: 'Pixel 8',
        createdAtUtc: createdAt,
      );
      expect(snap, equals(snap.copyWith()));
      expect(snap.copyWith(deviceHint: 'Galaxy S24'), isNot(equals(snap)));

      final BackupResult<BackupSnapshotEntity> ok =
          BackupSuccess<BackupSnapshotEntity>(snap);
      expect(ok.isSuccess, isTrue);
      expect(
        ok.fold(onFailure: (_) => 'err', onSuccess: (s) => s.id),
        equals('snap-01'),
      );

      const BackupResult<BackupSnapshotEntity> err =
          BackupFailureResult<BackupSnapshotEntity>(
        CorruptedBackupFailure('Invalid magic header'),
      );
      expect(err.isFailure, isTrue);
      expect(
        err.fold(onFailure: (f) => f.code, onSuccess: (_) => 'ok'),
        equals('CORRUPTED_BACKUP'),
      );

      const schemaErr = SchemaMismatchFailure('Backup schema v9 > app v7');
      const pinErr = InvalidBackupPinFailure('Wrong passphrase');
      const cloudErr = CloudEncryptionRequiredFailure();

      expect(schemaErr.code, equals('SCHEMA_MISMATCH'));
      expect(pinErr.code, equals('INVALID_BACKUP_PIN'));
      expect(cloudErr.code, equals('CLOUD_ENCRYPTION_REQUIRED'));
    });
  });
}
