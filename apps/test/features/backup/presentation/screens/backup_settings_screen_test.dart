import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/features/backup/domain/entities/backup_config_entity.dart';
import 'package:savoryx/features/backup/domain/entities/backup_metadata_entity.dart';
import 'package:savoryx/features/backup/domain/entities/backup_snapshot_entity.dart';
import 'package:savoryx/features/backup/domain/repositories/backup_repository.dart';
import 'package:savoryx/features/backup/domain/usecases/create_local_backup_usecase.dart';
import 'package:savoryx/features/backup/domain/usecases/fetch_cloud_backups_usecase.dart';
import 'package:savoryx/features/backup/domain/usecases/restore_backup_usecase.dart';
import 'package:savoryx/features/backup/domain/usecases/sync_cloud_backup_usecase.dart';
import 'package:savoryx/features/backup/presentation/bloc/backup_bloc.dart';
import 'package:savoryx/features/backup/presentation/bloc/backup_event.dart';
import 'package:savoryx/features/backup/presentation/screens/backup_settings_screen.dart';

class _FakeBackupRepository
    implements LocalBackupRepository, CloudBackupRepository {
  final List<BackupMetadataEntity> localItems = <BackupMetadataEntity>[];
  final List<BackupSnapshotEntity> cloudItems = <BackupSnapshotEntity>[];
  int restoreCalls = 0;

  @override
  Future<BackupResult<BackupMetadataEntity>> createLocalBackup(
    BackupConfigEntity config,
  ) async {
    final created = BackupMetadataEntity(
      schemaVersion: 7,
      createdAtUtc: DateTime.utc(2026, 12, 21, 13, 0, 0),
      appVersion: '1.0.0+1',
      deviceHint: config.deviceHint,
      tableCounts: const <String, int>{'local_transactions': 42},
      checksumSha256: 'a1b2c3d4e5f60718293a4b5c6d7e8f90',
      fileSizeBytes: 24576,
      isEncrypted: config.shouldEncrypt,
      fileName: 'savoryx_backup_20261221_130000.svrxbk',
      filePath: '/tmp/savoryx_backup_20261221_130000.svrxbk',
    );
    localItems.insert(0, created);
    return BackupSuccess<BackupMetadataEntity>(created);
  }

  @override
  Future<BackupResult<BackupMetadataEntity>> inspectLocalBackupFile(
    String filePath,
  ) async {
    return BackupSuccess<BackupMetadataEntity>(
      BackupMetadataEntity(
        schemaVersion: 7,
        createdAtUtc: DateTime.utc(2026, 12, 21, 13, 0, 0),
        appVersion: '1.0.0+1',
        deviceHint: 'Pixel 8',
        tableCounts: const <String, int>{'local_transactions': 10},
        checksumSha256: 'deadbeef00112233445566778899aabb',
        fileSizeBytes: 12288,
        isEncrypted: true,
        fileName: 'incoming_backup.svrxbk',
        filePath: filePath,
      ),
    );
  }

  @override
  Future<BackupResult<BackupMetadataEntity>> restoreFromLocalFile({
    required String filePath,
    String? passphrase,
  }) async {
    restoreCalls += 1;
    return BackupSuccess<BackupMetadataEntity>(
      BackupMetadataEntity(
        schemaVersion: 7,
        createdAtUtc: DateTime.utc(2026, 12, 21, 13, 0, 0),
        appVersion: '1.0.0+1',
        deviceHint: 'Pixel 8',
        tableCounts: const <String, int>{'local_transactions': 10},
        checksumSha256: 'deadbeef00112233445566778899aabb',
        fileSizeBytes: 12288,
        isEncrypted: true,
        fileName: 'incoming_backup.svrxbk',
        filePath: filePath,
      ),
    );
  }

  @override
  Future<BackupResult<List<BackupMetadataEntity>>> listLocalBackups() async =>
      BackupSuccess<List<BackupMetadataEntity>>(List.of(localItems));

  @override
  Future<BackupResult<void>> shareLocalBackup(String filePath) async =>
      const BackupSuccess<void>(null);

  @override
  Future<BackupResult<String?>> pickBackupFile() async =>
      const BackupSuccess<String?>('/tmp/picked.svrxbk');

  @override
  Future<BackupResult<BackupSnapshotEntity>> uploadEncryptedBackup({
    required String filePath,
    required int schemaVersion,
    required String deviceHint,
  }) async {
    final snap = BackupSnapshotEntity(
      id: 'snap-cloud-${cloudItems.length + 1}',
      fileName: 'savoryx_cloud_20261221.svrxbk',
      fileSizeBytes: 24576,
      schemaVersion: schemaVersion,
      checksumSha256: 'a1b2c3d4e5f60718293a4b5c6d7e8f90',
      deviceHint: deviceHint,
      createdAtUtc: DateTime.utc(2026, 12, 21, 13, 5, 0),
    );
    cloudItems.insert(0, snap);
    return BackupSuccess<BackupSnapshotEntity>(snap);
  }

  @override
  Future<BackupResult<List<BackupSnapshotEntity>>> listCloudSnapshots() async =>
      BackupSuccess<List<BackupSnapshotEntity>>(List.of(cloudItems));

  @override
  Future<BackupResult<String>> downloadCloudSnapshot({
    required String snapshotId,
    String? expectedSha256,
  }) async =>
      const BackupSuccess<String>('/tmp/downloaded_cloud.svrxbk');

  @override
  Future<BackupResult<void>> deleteCloudSnapshot(String snapshotId) async {
    cloudItems.removeWhere((BackupSnapshotEntity s) => s.id == snapshotId);
    return const BackupSuccess<void>(null);
  }
}

void main() {
  BackupBloc buildBloc(_FakeBackupRepository repo) {
    return BackupBloc(
      createLocalBackupUseCase: CreateLocalBackupUseCase(repo),
      restoreBackupUseCase: RestoreBackupUseCase(repo),
      syncCloudBackupUseCase: SyncCloudBackupUseCase(
        localRepository: repo,
        cloudRepository: repo,
      ),
      fetchCloudBackupsUseCase: FetchCloudBackupsUseCase(repo),
      localRepository: repo,
      cloudRepository: repo,
    );
  }

  group('BackupSettingsScreen Widget Tests (Task #141)', () {
    testWidgets(
        'renders local & cloud cards, creates local backup, and uploads encrypted cloud snapshot',
        (WidgetTester tester) async {
      final repo = _FakeBackupRepository();
      final bloc = buildBloc(repo)..add(const BackupStarted());
      addTearDown(bloc.close);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<BackupBloc>.value(
            value: bloc,
            child: const BackupSettingsScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(
        find.byKey(const ValueKey<String>('local_backup_card')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('cloud_vault_card')),
        findsOneWidget,
      );

      // 1. Create instant local backup via CreateBackupSheet
      await tester.tap(
        find.byKey(const ValueKey<String>('backup_create_local_button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(
        find.byKey(const ValueKey<String>('create_backup_sheet')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('create_backup_submit_button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump();

      expect(find.text('savoryx_backup_20261221_130000.svrxbk'), findsOneWidget);
      expect(find.text('Plain GZip'), findsOneWidget);

      // 2. Upload encrypted Cloud Vault snapshot
      await tester.drag(
        find.byKey(const PageStorageKey<String>('backup_settings_scroll_view')),
        const Offset(0, -250),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey<String>('backup_sync_cloud_button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await tester.enterText(
        find.byKey(const ValueKey<String>('create_backup_passphrase_input')),
        'SavoryxVault2026',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('create_backup_confirm_input')),
        'SavoryxVault2026',
      );
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey<String>('create_backup_submit_button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump();

      expect(find.text('savoryx_cloud_20261221.svrxbk'), findsOneWidget);
    });

    testWidgets(
        'opens RestorePromptModal with SHA-256 preview and confirms encrypted restore',
        (WidgetTester tester) async {
      final repo = _FakeBackupRepository();
      final bloc = buildBloc(repo)..add(const BackupStarted());
      addTearDown(bloc.close);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<BackupBloc>.value(
            value: bloc,
            child: const BackupSettingsScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      bloc.add(const BackupExternalFileOpened('/cache/imports/incoming.svrxbk'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(
        find.byKey(const ValueKey<String>('restore_prompt_modal')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('restore_modal_sha256_text')),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const ValueKey<String>('restore_passphrase_input')),
        'SavoryxVault2026',
      );
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey<String>('restore_confirm_button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump();

      expect(repo.restoreCalls, equals(1));
      expect(
        find.byKey(const ValueKey<String>('restore_prompt_modal')),
        findsNothing,
      );
    });
  });
}
