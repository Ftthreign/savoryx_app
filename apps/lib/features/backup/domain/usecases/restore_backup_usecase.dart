import 'package:savoryx/features/backup/domain/entities/backup_metadata_entity.dart';
import 'package:savoryx/features/backup/domain/repositories/backup_repository.dart';

/// Single-responsibility use case to atomically restore local SQLite state
/// from a `.svrxbk` archive file.
class RestoreBackupUseCase {
  const RestoreBackupUseCase(this._repository);

  final LocalBackupRepository _repository;

  Future<BackupResult<BackupMetadataEntity>> call({
    required String filePath,
    String? passphrase,
  }) {
    return _repository.restoreFromLocalFile(
      filePath: filePath,
      passphrase: passphrase,
    );
  }
}
