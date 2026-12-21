import 'package:equatable/equatable.dart';
import 'package:savoryx/core/error/failures.dart';
import 'package:savoryx/features/backup/domain/entities/backup_config_entity.dart';
import 'package:savoryx/features/backup/domain/entities/backup_metadata_entity.dart';
import 'package:savoryx/features/backup/domain/entities/backup_snapshot_entity.dart';

/// Type-safe discriminated union representing the outcome of a backup operation.
sealed class BackupResult<T> extends Equatable {
  const BackupResult();

  bool get isSuccess => this is BackupSuccess<T>;
  bool get isFailure => this is BackupFailureResult<T>;

  R fold<R>({
    required R Function(Failure failure) onFailure,
    required R Function(T data) onSuccess,
  }) {
    return switch (this) {
      BackupSuccess<T>(:final data) => onSuccess(data),
      BackupFailureResult<T>(:final failure) => onFailure(failure),
    };
  }
}

final class BackupSuccess<T> extends BackupResult<T> {
  const BackupSuccess(this.data);

  final T data;

  @override
  List<Object?> get props => <Object?>[data];
}

final class BackupFailureResult<T> extends BackupResult<T> {
  const BackupFailureResult(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => <Object?>[failure];
}

/// ISP-segregated contract for offline-first local `.svrxbk` dump, inspection,
/// atomic restoration, and local file sharing.
abstract interface class LocalBackupRepository {
  Future<BackupResult<BackupMetadataEntity>> createLocalBackup(
    BackupConfigEntity config,
  );

  Future<BackupResult<BackupMetadataEntity>> inspectLocalBackupFile(
    String filePath,
  );

  Future<BackupResult<BackupMetadataEntity>> restoreFromLocalFile({
    required String filePath,
    String? passphrase,
  });

  Future<BackupResult<List<BackupMetadataEntity>>> listLocalBackups();

  Future<BackupResult<void>> shareLocalBackup(String filePath);

  Future<BackupResult<String?>> pickBackupFile();
}

/// ISP-segregated contract for Zero-Knowledge Cloud Vault remote snapshot sync.
abstract interface class CloudBackupRepository {
  Future<BackupResult<BackupSnapshotEntity>> uploadEncryptedBackup({
    required String filePath,
    required int schemaVersion,
    required String deviceHint,
  });

  Future<BackupResult<List<BackupSnapshotEntity>>> listCloudSnapshots();

  Future<BackupResult<String>> downloadCloudSnapshot({
    required String snapshotId,
    String? expectedSha256,
  });

  Future<BackupResult<void>> deleteCloudSnapshot(String snapshotId);
}

/// ISP-segregated gateway for OS deep file association intents (`.svrxbk`).
abstract interface class BackupIntentGateway {
  Future<String?> consumeInitialBackupFilePath();

  Stream<String> watchIncomingBackupFilePaths();
}
