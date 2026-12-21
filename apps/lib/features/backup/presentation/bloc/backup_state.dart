import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:savoryx/features/backup/domain/entities/backup_metadata_entity.dart';
import 'package:savoryx/features/backup/domain/entities/backup_snapshot_entity.dart';

/// Active background operation lifecycle for [BackupBloc].
enum BackupOperationStatus {
  idle,
  exporting,
  uploading,
  downloading,
  restoring,
}

/// Immutable state for [BackupBloc].
@immutable
final class BackupState extends Equatable {
  const BackupState({
    this.status = BackupOperationStatus.idle,
    this.localBackups = const <BackupMetadataEntity>[],
    this.cloudSnapshots = const <BackupSnapshotEntity>[],
    this.pendingRestoreTarget,
    this.feedbackMessage,
    this.errorMessage,
  });

  final BackupOperationStatus status;
  final List<BackupMetadataEntity> localBackups;
  final List<BackupSnapshotEntity> cloudSnapshots;
  final BackupMetadataEntity? pendingRestoreTarget;
  final String? feedbackMessage;
  final String? errorMessage;

  bool get isBusy => status != BackupOperationStatus.idle;

  BackupMetadataEntity? get latestLocalBackup =>
      localBackups.isEmpty ? null : localBackups.first;

  BackupState copyWith({
    BackupOperationStatus? status,
    List<BackupMetadataEntity>? localBackups,
    List<BackupSnapshotEntity>? cloudSnapshots,
    BackupMetadataEntity? pendingRestoreTarget,
    bool clearPendingRestoreTarget = false,
    String? feedbackMessage,
    bool clearFeedback = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return BackupState(
      status: status ?? this.status,
      localBackups: localBackups ?? this.localBackups,
      cloudSnapshots: cloudSnapshots ?? this.cloudSnapshots,
      pendingRestoreTarget: clearPendingRestoreTarget
          ? null
          : (pendingRestoreTarget ?? this.pendingRestoreTarget),
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        status,
        localBackups,
        cloudSnapshots,
        pendingRestoreTarget,
        feedbackMessage,
        errorMessage,
      ];
}
