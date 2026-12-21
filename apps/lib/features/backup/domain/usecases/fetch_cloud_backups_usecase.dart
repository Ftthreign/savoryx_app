import 'package:savoryx/features/backup/domain/entities/backup_snapshot_entity.dart';
import 'package:savoryx/features/backup/domain/repositories/backup_repository.dart';

/// Single-responsibility use case to fetch the user's rolling Cloud Vault
/// snapshot list (up to 3 snapshots).
class FetchCloudBackupsUseCase {
  const FetchCloudBackupsUseCase(this._repository);

  final CloudBackupRepository _repository;

  Future<BackupResult<List<BackupSnapshotEntity>>> call() {
    return _repository.listCloudSnapshots();
  }
}
