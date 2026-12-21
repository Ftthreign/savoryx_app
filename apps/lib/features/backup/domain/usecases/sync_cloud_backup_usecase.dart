import 'package:savoryx/core/error/failures.dart';
import 'package:savoryx/features/backup/domain/entities/backup_config_entity.dart';
import 'package:savoryx/features/backup/domain/entities/backup_snapshot_entity.dart';
import 'package:savoryx/features/backup/domain/repositories/backup_repository.dart';

/// Single-responsibility use case that creates an AES-256-GCM encrypted (`0x01`)
/// `.svrxbk` backup locally and uploads it to the Zero-Knowledge Cloud Vault.
class SyncCloudBackupUseCase {
  const SyncCloudBackupUseCase({
    required LocalBackupRepository localRepository,
    required CloudBackupRepository cloudRepository,
  })  : _localRepository = localRepository,
        _cloudRepository = cloudRepository;

  final LocalBackupRepository _localRepository;
  final CloudBackupRepository _cloudRepository;

  Future<BackupResult<BackupSnapshotEntity>> call({
    required String passphrase,
    String deviceHint = 'Savoryx Android',
  }) async {
    if (passphrase.trim().isEmpty) {
      return const BackupFailureResult<BackupSnapshotEntity>(
        CloudEncryptionRequiredFailure(),
      );
    }

    final localResult = await _localRepository.createLocalBackup(
      BackupConfigEntity(
        mode: BackupMode.encryptedCloud,
        passphrase: passphrase,
        deviceHint: deviceHint,
      ),
    );

    switch (localResult) {
      case BackupFailureResult(:final failure):
        return BackupFailureResult<BackupSnapshotEntity>(failure);
      case BackupSuccess(:final data):
        final path = data.filePath;
        if (path == null || path.isEmpty) {
          return const BackupFailureResult<BackupSnapshotEntity>(
            CorruptedBackupFailure('Path file backup lokal tidak tersedia.'),
          );
        }
        return _cloudRepository.uploadEncryptedBackup(
          filePath: path,
          schemaVersion: data.schemaVersion,
          deviceHint: data.deviceHint,
        );
    }
  }
}
