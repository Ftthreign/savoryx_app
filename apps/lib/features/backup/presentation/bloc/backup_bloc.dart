import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:savoryx/features/backup/domain/entities/backup_metadata_entity.dart';
import 'package:savoryx/features/backup/domain/entities/backup_snapshot_entity.dart';
import 'package:savoryx/features/backup/domain/repositories/backup_repository.dart';
import 'package:savoryx/features/backup/domain/usecases/create_local_backup_usecase.dart';
import 'package:savoryx/features/backup/domain/usecases/fetch_cloud_backups_usecase.dart';
import 'package:savoryx/features/backup/domain/usecases/restore_backup_usecase.dart';
import 'package:savoryx/features/backup/domain/usecases/sync_cloud_backup_usecase.dart';
import 'package:savoryx/features/backup/presentation/bloc/backup_event.dart';
import 'package:savoryx/features/backup/presentation/bloc/backup_state.dart';

/// Orchestrates local `.svrxbk` backup/restore, Zero-Knowledge Cloud Vault
/// snapshot synchronization, and OS deep file association prompts.
class BackupBloc extends Bloc<BackupEvent, BackupState> {
  BackupBloc({
    required CreateLocalBackupUseCase createLocalBackupUseCase,
    required RestoreBackupUseCase restoreBackupUseCase,
    required SyncCloudBackupUseCase syncCloudBackupUseCase,
    required FetchCloudBackupsUseCase fetchCloudBackupsUseCase,
    required LocalBackupRepository localRepository,
    required CloudBackupRepository cloudRepository,
    BackupIntentGateway? intentGateway,
  })  : _createLocalBackupUseCase = createLocalBackupUseCase,
        _restoreBackupUseCase = restoreBackupUseCase,
        _syncCloudBackupUseCase = syncCloudBackupUseCase,
        _fetchCloudBackupsUseCase = fetchCloudBackupsUseCase,
        _localRepository = localRepository,
        _cloudRepository = cloudRepository,
        _intentGateway = intentGateway,
        super(const BackupState()) {
    on<BackupStarted>(_onStarted);
    on<BackupLocalCreateRequested>(_onLocalCreateRequested);
    on<BackupCloudSyncRequested>(_onCloudSyncRequested);
    on<BackupCloudSnapshotsRefreshed>(_onCloudSnapshotsRefreshed);
    on<BackupFilePickedRequested>(_onFilePickedRequested);
    on<BackupExternalFileOpened>(_onExternalFileOpened);
    on<BackupRestoreConfirmed>(_onRestoreConfirmed);
    on<BackupLocalShareRequested>(_onLocalShareRequested);
    on<BackupCloudSnapshotDownloadRequested>(_onCloudSnapshotDownloadRequested);
    on<BackupCloudSnapshotDeleteRequested>(_onCloudSnapshotDeleteRequested);
    on<BackupPendingRestoreCleared>(_onPendingRestoreCleared);
    on<BackupFeedbackCleared>(_onFeedbackCleared);
  }

  final CreateLocalBackupUseCase _createLocalBackupUseCase;
  final RestoreBackupUseCase _restoreBackupUseCase;
  final SyncCloudBackupUseCase _syncCloudBackupUseCase;
  final FetchCloudBackupsUseCase _fetchCloudBackupsUseCase;
  final LocalBackupRepository _localRepository;
  final CloudBackupRepository _cloudRepository;
  final BackupIntentGateway? _intentGateway;

  StreamSubscription<String>? _intentSubscription;

  Future<void> _onStarted(
    BackupStarted event,
    Emitter<BackupState> emit,
  ) async {
    final localResult = await _localRepository.listLocalBackups();
    final localItems = localResult.fold<List<BackupMetadataEntity>>(
      onFailure: (_) => state.localBackups,
      onSuccess: (List<BackupMetadataEntity> list) => list,
    );

    final cloudResult = await _fetchCloudBackupsUseCase();
    final cloudItems = cloudResult.fold<List<BackupSnapshotEntity>>(
      onFailure: (_) => state.cloudSnapshots,
      onSuccess: (List<BackupSnapshotEntity> list) => list,
    );

    emit(
      state.copyWith(
        status: BackupOperationStatus.idle,
        localBackups: localItems,
        cloudSnapshots: cloudItems,
        clearError: true,
      ),
    );

    final gateway = _intentGateway;
    if (gateway != null) {
      await _intentSubscription?.cancel();
      _intentSubscription = gateway.watchIncomingBackupFilePaths().listen(
        (String path) {
          if (!isClosed) {
            add(BackupExternalFileOpened(path));
          }
        },
      );

      final initialPath = await gateway.consumeInitialBackupFilePath();
      if (initialPath != null && initialPath.isNotEmpty && !isClosed) {
        add(BackupExternalFileOpened(initialPath));
      }
    }
  }

  Future<void> _onLocalCreateRequested(
    BackupLocalCreateRequested event,
    Emitter<BackupState> emit,
  ) async {
    emit(
      state.copyWith(
        status: BackupOperationStatus.exporting,
        clearError: true,
        clearFeedback: true,
      ),
    );

    final result = await _createLocalBackupUseCase(event.config);
    switch (result) {
      case BackupFailureResult(:final failure):
        emit(
          state.copyWith(
            status: BackupOperationStatus.idle,
            errorMessage: failure.message,
          ),
        );
      case BackupSuccess(:final data):
        final updated = <BackupMetadataEntity>[
          data,
          ...state.localBackups.where(
            (BackupMetadataEntity item) => item.filePath != data.filePath,
          ),
        ];
        emit(
          state.copyWith(
            status: BackupOperationStatus.idle,
            localBackups: updated,
            feedbackMessage: 'Backup lokal tersimpan: ${data.fileName}',
          ),
        );
    }
  }

  Future<void> _onCloudSyncRequested(
    BackupCloudSyncRequested event,
    Emitter<BackupState> emit,
  ) async {
    emit(
      state.copyWith(
        status: BackupOperationStatus.uploading,
        clearError: true,
        clearFeedback: true,
      ),
    );

    final result = await _syncCloudBackupUseCase(
      passphrase: event.passphrase,
      deviceHint: event.deviceHint,
    );

    switch (result) {
      case BackupFailureResult(:final failure):
        emit(
          state.copyWith(
            status: BackupOperationStatus.idle,
            errorMessage: failure.message,
          ),
        );
      case BackupSuccess(:final data):
        final refreshedCloud = await _fetchCloudBackupsUseCase();
        final refreshedLocal = await _localRepository.listLocalBackups();
        final cloudItems = refreshedCloud.fold<List<BackupSnapshotEntity>>(
          onFailure: (_) => <BackupSnapshotEntity>[
            data,
            ...state.cloudSnapshots.where((s) => s.id != data.id),
          ].take(3).toList(),
          onSuccess: (List<BackupSnapshotEntity> list) => list,
        );
        final localItems = refreshedLocal.fold<List<BackupMetadataEntity>>(
          onFailure: (_) => state.localBackups,
          onSuccess: (List<BackupMetadataEntity> list) => list,
        );

        emit(
          state.copyWith(
            status: BackupOperationStatus.idle,
            localBackups: localItems,
            cloudSnapshots: cloudItems,
            feedbackMessage:
                'Snapshot terenkripsi berhasil diunggah ke Cloud Vault.',
          ),
        );
    }
  }

  Future<void> _onCloudSnapshotsRefreshed(
    BackupCloudSnapshotsRefreshed event,
    Emitter<BackupState> emit,
  ) async {
    emit(
      state.copyWith(
        status: BackupOperationStatus.downloading,
        clearError: true,
      ),
    );

    final result = await _fetchCloudBackupsUseCase();
    switch (result) {
      case BackupFailureResult(:final failure):
        emit(
          state.copyWith(
            status: BackupOperationStatus.idle,
            errorMessage: failure.message,
          ),
        );
      case BackupSuccess(:final data):
        emit(
          state.copyWith(
            status: BackupOperationStatus.idle,
            cloudSnapshots: data,
          ),
        );
    }
  }

  Future<void> _onFilePickedRequested(
    BackupFilePickedRequested event,
    Emitter<BackupState> emit,
  ) async {
    final pickedResult = await _localRepository.pickBackupFile();
    switch (pickedResult) {
      case BackupFailureResult(:final failure):
        emit(state.copyWith(errorMessage: failure.message));
      case BackupSuccess(:final data):
        if (data != null && data.isNotEmpty) {
          add(BackupExternalFileOpened(data));
        }
    }
  }

  Future<void> _onExternalFileOpened(
    BackupExternalFileOpened event,
    Emitter<BackupState> emit,
  ) async {
    final inspected =
        await _localRepository.inspectLocalBackupFile(event.filePath);
    switch (inspected) {
      case BackupFailureResult(:final failure):
        emit(
          state.copyWith(
            status: BackupOperationStatus.idle,
            errorMessage: failure.message,
          ),
        );
      case BackupSuccess(:final data):
        emit(
          state.copyWith(
            status: BackupOperationStatus.idle,
            pendingRestoreTarget: data,
            clearError: true,
          ),
        );
    }
  }

  Future<void> _onRestoreConfirmed(
    BackupRestoreConfirmed event,
    Emitter<BackupState> emit,
  ) async {
    emit(
      state.copyWith(
        status: BackupOperationStatus.restoring,
        clearError: true,
        clearFeedback: true,
      ),
    );

    final result = await _restoreBackupUseCase(
      filePath: event.filePath,
      passphrase: event.passphrase,
    );

    switch (result) {
      case BackupFailureResult(:final failure):
        emit(
          state.copyWith(
            status: BackupOperationStatus.idle,
            errorMessage: failure.message,
          ),
        );
      case BackupSuccess(:final data):
        emit(
          state.copyWith(
            status: BackupOperationStatus.idle,
            clearPendingRestoreTarget: true,
            feedbackMessage:
                'Restorasi selesai (${data.totalRecords} data dipulihkan).',
          ),
        );
    }
  }

  Future<void> _onLocalShareRequested(
    BackupLocalShareRequested event,
    Emitter<BackupState> emit,
  ) async {
    final result = await _localRepository.shareLocalBackup(event.filePath);
    if (result case BackupFailureResult(:final failure)) {
      emit(state.copyWith(errorMessage: failure.message));
    }
  }

  Future<void> _onCloudSnapshotDownloadRequested(
    BackupCloudSnapshotDownloadRequested event,
    Emitter<BackupState> emit,
  ) async {
    emit(
      state.copyWith(
        status: BackupOperationStatus.downloading,
        clearError: true,
        clearFeedback: true,
      ),
    );

    final downloadResult = await _cloudRepository.downloadCloudSnapshot(
      snapshotId: event.snapshot.id,
      expectedSha256: event.snapshot.checksumSha256,
    );

    switch (downloadResult) {
      case BackupFailureResult(:final failure):
        emit(
          state.copyWith(
            status: BackupOperationStatus.idle,
            errorMessage: failure.message,
          ),
        );
      case BackupSuccess(:final data):
        add(BackupExternalFileOpened(data));
    }
  }

  Future<void> _onCloudSnapshotDeleteRequested(
    BackupCloudSnapshotDeleteRequested event,
    Emitter<BackupState> emit,
  ) async {
    final result = await _cloudRepository.deleteCloudSnapshot(event.snapshotId);
    switch (result) {
      case BackupFailureResult(:final failure):
        emit(state.copyWith(errorMessage: failure.message));
      case BackupSuccess():
        emit(
          state.copyWith(
            cloudSnapshots: state.cloudSnapshots
                .where((BackupSnapshotEntity s) => s.id != event.snapshotId)
                .toList(),
            feedbackMessage: 'Snapshot dihapus dari Cloud Vault.',
          ),
        );
    }
  }

  void _onPendingRestoreCleared(
    BackupPendingRestoreCleared event,
    Emitter<BackupState> emit,
  ) {
    emit(state.copyWith(clearPendingRestoreTarget: true));
  }

  void _onFeedbackCleared(
    BackupFeedbackCleared event,
    Emitter<BackupState> emit,
  ) {
    emit(state.copyWith(clearFeedback: true, clearError: true));
  }

  @override
  Future<void> close() async {
    await _intentSubscription?.cancel();
    return super.close();
  }
}
