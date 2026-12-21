import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/widgets/clay_card.dart';
import 'package:savoryx/features/backup/domain/entities/backup_config_entity.dart';
import 'package:savoryx/features/backup/domain/entities/backup_metadata_entity.dart';
import 'package:savoryx/features/backup/domain/entities/backup_snapshot_entity.dart';
import 'package:savoryx/features/backup/presentation/bloc/backup_bloc.dart';
import 'package:savoryx/features/backup/presentation/bloc/backup_event.dart';
import 'package:savoryx/features/backup/presentation/bloc/backup_state.dart';
import 'package:savoryx/features/backup/presentation/widgets/cloud_vault_card.dart';
import 'package:savoryx/features/backup/presentation/widgets/create_backup_sheet.dart';
import 'package:savoryx/features/backup/presentation/widgets/local_backup_card.dart';
import 'package:savoryx/features/backup/presentation/widgets/restore_prompt_modal.dart';

/// Dedicated Claymorphism screen for `.svrxbk` Local Binary Backup and
/// Zero-Knowledge Cloud Vault snapshot management.
class BackupSettingsScreen extends StatefulWidget {
  const BackupSettingsScreen({super.key});

  @override
  State<BackupSettingsScreen> createState() => _BackupSettingsScreenState();
}

class _BackupSettingsScreenState extends State<BackupSettingsScreen> {
  bool _isRestoreDialogOpen = false;

  Future<void> _openCreateSheet(
    BuildContext context, {
    required BackupMode initialMode,
  }) async {
    final bloc = context.read<BackupBloc>();
    final config = await showModalBottomSheet<BackupConfigEntity>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CreateBackupSheet(initialMode: initialMode),
    );

    if (config == null || !mounted) {
      return;
    }

    if (config.mode == BackupMode.encryptedCloud) {
      bloc.add(
        BackupCloudSyncRequested(
          passphrase: config.passphrase ?? '',
          deviceHint: config.deviceHint,
        ),
      );
    } else {
      bloc.add(BackupLocalCreateRequested(config));
    }
  }

  Future<void> _openRestoreModal(
    BuildContext context,
    BackupMetadataEntity target,
  ) async {
    if (_isRestoreDialogOpen) {
      return;
    }
    _isRestoreDialogOpen = true;
    final bloc = context.read<BackupBloc>();

    final passphrase = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => RestorePromptModal(target: target),
    );

    _isRestoreDialogOpen = false;
    if (!mounted) {
      return;
    }

    final targetPath = target.filePath;
    if (passphrase != null && targetPath != null && targetPath.isNotEmpty) {
      bloc.add(
        BackupRestoreConfirmed(
          filePath: targetPath,
          passphrase: passphrase.isEmpty ? null : passphrase,
        ),
      );
    } else {
      bloc.add(const BackupPendingRestoreCleared());
    }
  }

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Backup & Cloud Vault',
          style: ClayTypography.headlineSm(color: onSurface),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: BlocConsumer<BackupBloc, BackupState>(
        listener: (BuildContext context, BackupState state) {
          final pendingTarget = state.pendingRestoreTarget;
          if (pendingTarget != null && !state.isBusy) {
            _openRestoreModal(context, pendingTarget);
          }

          final message = state.errorMessage ?? state.feedbackMessage;
          if (message != null && message.isNotEmpty) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(message),
                  backgroundColor: state.errorMessage != null
                      ? ClayColors.primary
                      : ClayColors.tertiaryContainer,
                ),
              );
            context.read<BackupBloc>().add(const BackupFeedbackCleared());
          }
        },
        builder: (BuildContext context, BackupState state) {
          final bloc = context.read<BackupBloc>();
          final latest = state.latestLocalBackup;

          return SafeArea(
            child: SingleChildScrollView(
              key: const PageStorageKey<String>('backup_settings_scroll_view'),
              padding: const EdgeInsets.fromLTRB(20.0, 8.0, 20.0, 32.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (state.isBusy) ...<Widget>[
                    _OperationProgressBanner(status: state.status),
                    const SizedBox(height: 16.0),
                  ],
                  LocalBackupCard(
                    latestBackup: latest,
                    isBusy: state.isBusy,
                    onCreateTap: () => _openCreateSheet(
                      context,
                      initialMode: BackupMode.instantLocal,
                    ),
                    onImportTap: () =>
                        bloc.add(const BackupFilePickedRequested()),
                    onShareLatestTap: latest?.filePath != null
                        ? () {
                            final path = latest?.filePath;
                            if (path != null) {
                              bloc.add(BackupLocalShareRequested(path));
                            }
                          }
                        : null,
                  ),
                  const SizedBox(height: 20.0),
                  CloudVaultCard(
                    snapshots: state.cloudSnapshots,
                    isBusy: state.isBusy,
                    onSyncCloudTap: () => _openCreateSheet(
                      context,
                      initialMode: BackupMode.encryptedCloud,
                    ),
                    onRefreshTap: () =>
                        bloc.add(const BackupCloudSnapshotsRefreshed()),
                    onDownloadSnapshot: (BackupSnapshotEntity snap) => bloc.add(
                      BackupCloudSnapshotDownloadRequested(snap),
                    ),
                    onDeleteSnapshot: (BackupSnapshotEntity snap) => bloc.add(
                      BackupCloudSnapshotDeleteRequested(snap.id),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OperationProgressBanner extends StatelessWidget {
  const _OperationProgressBanner({required this.status});

  final BackupOperationStatus status;

  @override
  Widget build(BuildContext context) {
    final label = switch (status) {
      BackupOperationStatus.exporting =>
        'Mengekstrak & mengenkripsi arsip .svrxbk...',
      BackupOperationStatus.uploading =>
        'Mengunggah snapshot terenkripsi ke Cloud Vault...',
      BackupOperationStatus.downloading =>
        'Mengunduh & memverifikasi SHA-256 snapshot...',
      BackupOperationStatus.restoring =>
        'Memulihkan database secara atomik (PRAGMA foreign_key_check)...',
      BackupOperationStatus.idle => '',
    };

    return ClayCard(
      key: const ValueKey<String>('backup_progress_banner'),
      borderRadius: BorderRadius.circular(18.0),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        children: <Widget>[
          const SizedBox(
            width: 18.0,
            height: 18.0,
            child: CircularProgressIndicator(strokeWidth: 2.2),
          ),
          const SizedBox(width: 12.0),
          Expanded(
            child: Text(
              label,
              style: ClayTypography.labelMd(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
