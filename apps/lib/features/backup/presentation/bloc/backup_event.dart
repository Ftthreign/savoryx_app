import 'package:equatable/equatable.dart';
import 'package:savoryx/features/backup/domain/entities/backup_config_entity.dart';
import 'package:savoryx/features/backup/domain/entities/backup_snapshot_entity.dart';

/// Events processed by [BackupBloc] for local `.svrxbk` and Cloud Vault flows.
sealed class BackupEvent extends Equatable {
  const BackupEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

final class BackupStarted extends BackupEvent {
  const BackupStarted();
}

final class BackupLocalCreateRequested extends BackupEvent {
  const BackupLocalCreateRequested(this.config);

  final BackupConfigEntity config;

  @override
  List<Object?> get props => <Object?>[config];
}

final class BackupCloudSyncRequested extends BackupEvent {
  const BackupCloudSyncRequested({
    required this.passphrase,
    this.deviceHint = 'Savoryx Android',
  });

  final String passphrase;
  final String deviceHint;

  @override
  List<Object?> get props => <Object?>[passphrase, deviceHint];
}

final class BackupCloudSnapshotsRefreshed extends BackupEvent {
  const BackupCloudSnapshotsRefreshed();
}

final class BackupFilePickedRequested extends BackupEvent {
  const BackupFilePickedRequested();
}

final class BackupExternalFileOpened extends BackupEvent {
  const BackupExternalFileOpened(this.filePath);

  final String filePath;

  @override
  List<Object?> get props => <Object?>[filePath];
}

final class BackupRestoreConfirmed extends BackupEvent {
  const BackupRestoreConfirmed({
    required this.filePath,
    this.passphrase,
  });

  final String filePath;
  final String? passphrase;

  @override
  List<Object?> get props => <Object?>[filePath, passphrase];
}

final class BackupLocalShareRequested extends BackupEvent {
  const BackupLocalShareRequested(this.filePath);

  final String filePath;

  @override
  List<Object?> get props => <Object?>[filePath];
}

final class BackupCloudSnapshotDownloadRequested extends BackupEvent {
  const BackupCloudSnapshotDownloadRequested(this.snapshot);

  final BackupSnapshotEntity snapshot;

  @override
  List<Object?> get props => <Object?>[snapshot];
}

final class BackupCloudSnapshotDeleteRequested extends BackupEvent {
  const BackupCloudSnapshotDeleteRequested(this.snapshotId);

  final String snapshotId;

  @override
  List<Object?> get props => <Object?>[snapshotId];
}

final class BackupPendingRestoreCleared extends BackupEvent {
  const BackupPendingRestoreCleared();
}

final class BackupFeedbackCleared extends BackupEvent {
  const BackupFeedbackCleared();
}
