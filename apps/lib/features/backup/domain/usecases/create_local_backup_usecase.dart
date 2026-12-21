import 'package:savoryx/features/backup/domain/entities/backup_config_entity.dart';
import 'package:savoryx/features/backup/domain/entities/backup_metadata_entity.dart';
import 'package:savoryx/features/backup/domain/repositories/backup_repository.dart';

/// Single-responsibility use case to create a local `.svrxbk` backup archive.
class CreateLocalBackupUseCase {
  const CreateLocalBackupUseCase(this._repository);

  final LocalBackupRepository _repository;

  Future<BackupResult<BackupMetadataEntity>> call(BackupConfigEntity config) {
    return _repository.createLocalBackup(config);
  }
}
