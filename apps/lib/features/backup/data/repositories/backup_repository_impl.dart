import 'package:dio/dio.dart';
import 'package:savoryx/core/codec/svrxbk_codec.dart';
import 'package:savoryx/core/error/failures.dart';
import 'package:savoryx/core/security/backup_cipher.dart';
import 'package:savoryx/features/backup/data/datasources/cloud_backup_remote_datasource.dart';
import 'package:savoryx/features/backup/data/datasources/file_system_datasource.dart';
import 'package:savoryx/features/backup/data/datasources/local_db_dump_datasource.dart';
import 'package:savoryx/features/backup/data/datasources/local_db_restore_datasource.dart';
import 'package:savoryx/features/backup/data/models/backup_snapshot_model.dart';
import 'package:savoryx/features/backup/domain/entities/backup_config_entity.dart';
import 'package:savoryx/features/backup/domain/entities/backup_metadata_entity.dart';
import 'package:savoryx/features/backup/domain/entities/backup_snapshot_entity.dart';
import 'package:savoryx/features/backup/domain/repositories/backup_repository.dart';

/// Concrete repository orchestrating local Drift dump/restore, `.svrxbk`
/// binary encoding/decoding, local file persistence, and Zero-Knowledge Cloud
/// Vault synchronization.
class BackupRepositoryImpl
    implements LocalBackupRepository, CloudBackupRepository {
  BackupRepositoryImpl({
    required LocalDbDumpDataSource dumpDataSource,
    required LocalDbRestoreDataSource restoreDataSource,
    required FileSystemDataSource fileSystemDataSource,
    CloudBackupRemoteDataSource? remoteDataSource,
    int pbkdf2Iterations = BackupCipher.defaultPbkdf2Iterations,
    String appVersion = '1.0.0+1',
  })  : _dumpDataSource = dumpDataSource,
        _restoreDataSource = restoreDataSource,
        _fileSystemDataSource = fileSystemDataSource,
        _remoteDataSource = remoteDataSource,
        _pbkdf2Iterations = pbkdf2Iterations,
        _appVersion = appVersion;

  final LocalDbDumpDataSource _dumpDataSource;
  final LocalDbRestoreDataSource _restoreDataSource;
  final FileSystemDataSource _fileSystemDataSource;
  final CloudBackupRemoteDataSource? _remoteDataSource;
  final int _pbkdf2Iterations;
  final String _appVersion;

  @override
  Future<BackupResult<BackupMetadataEntity>> createLocalBackup(
    BackupConfigEntity config,
  ) async {
    if (config.isMissingRequiredPassphrase) {
      return const BackupFailureResult<BackupMetadataEntity>(
        InvalidBackupPinFailure(
          'Passphrase/PIN wajib diisi untuk backup terenkripsi.',
        ),
      );
    }

    try {
      final dump = await _dumpDataSource.extractDump(
        appVersion: _appVersion,
        deviceHint: config.deviceHint,
      );

      final encoded = await SvrxbkCodec.encode(
        jsonPayload: dump.jsonPayload,
        encrypt: config.shouldEncrypt,
        passphrase: config.passphrase,
        pbkdf2Iterations: _pbkdf2Iterations,
      );

      final fileInfo = await _fileSystemDataSource.writeBackupBytes(
        bytes: encoded,
      );

      return BackupSuccess<BackupMetadataEntity>(
        BackupMetadataEntity(
          schemaVersion: dump.schemaVersion,
          createdAtUtc: dump.exportedAtUtc,
          appVersion: dump.appVersion,
          deviceHint: dump.deviceHint,
          tableCounts: dump.tableCounts,
          checksumSha256: fileInfo.checksumSha256,
          fileSizeBytes: fileInfo.fileSizeBytes,
          isEncrypted: config.shouldEncrypt,
          fileName: fileInfo.fileName,
          filePath: fileInfo.filePath,
        ),
      );
    } catch (e) {
      return BackupFailureResult<BackupMetadataEntity>(
        DatabaseFailure('Gagal membuat backup lokal: $e'),
      );
    }
  }

  @override
  Future<BackupResult<BackupMetadataEntity>> inspectLocalBackupFile(
    String filePath,
  ) async {
    try {
      final bytes = await _fileSystemDataSource.readBackupBytes(filePath);
      final metrics = await _fileSystemDataSource.inspectFileMetrics(filePath);
      final header = SvrxbkCodec.inspectHeader(bytes);

      return BackupSuccess<BackupMetadataEntity>(
        BackupMetadataEntity(
          schemaVersion: 0,
          createdAtUtc: metrics.modifiedAtUtc,
          appVersion: _appVersion,
          deviceHint: 'Local File',
          tableCounts: const <String, int>{},
          checksumSha256: metrics.checksumSha256,
          fileSizeBytes: metrics.fileSizeBytes,
          isEncrypted: header.isEncrypted,
          fileName: metrics.fileName,
          filePath: metrics.filePath,
        ),
      );
    } on SvrxbkFormatException catch (e) {
      return BackupFailureResult<BackupMetadataEntity>(
        CorruptedBackupFailure(e.message),
      );
    } catch (e) {
      return BackupFailureResult<BackupMetadataEntity>(
        CorruptedBackupFailure('Tidak dapat memeriksa file backup: $e'),
      );
    }
  }

  @override
  Future<BackupResult<BackupMetadataEntity>> restoreFromLocalFile({
    required String filePath,
    String? passphrase,
  }) async {
    try {
      final bytes = await _fileSystemDataSource.readBackupBytes(filePath);
      final metrics = await _fileSystemDataSource.inspectFileMetrics(filePath);

      final decoded = await SvrxbkCodec.decode(
        bytes: bytes,
        passphrase: passphrase,
        pbkdf2Iterations: _pbkdf2Iterations,
      );

      final restored =
          await _restoreDataSource.restoreFromJson(decoded.jsonPayload);

      return BackupSuccess<BackupMetadataEntity>(
        BackupMetadataEntity(
          schemaVersion: restored.schemaVersion,
          createdAtUtc: restored.exportedAtUtc,
          appVersion: restored.appVersion,
          deviceHint: restored.deviceHint,
          tableCounts: restored.restoredTableCounts,
          checksumSha256: metrics.checksumSha256,
          fileSizeBytes: metrics.fileSizeBytes,
          isEncrypted: decoded.header.isEncrypted,
          fileName: metrics.fileName,
          filePath: metrics.filePath,
        ),
      );
    } on SvrxbkAuthenticationException catch (e) {
      return BackupFailureResult<BackupMetadataEntity>(
        InvalidBackupPinFailure(e.message),
      );
    } on SvrxbkFormatException catch (e) {
      return BackupFailureResult<BackupMetadataEntity>(
        CorruptedBackupFailure(e.message),
      );
    } on BackupSchemaMismatchException catch (e) {
      return BackupFailureResult<BackupMetadataEntity>(
        SchemaMismatchFailure(e.toString()),
      );
    } on BackupRestoreIntegrityException catch (e) {
      return BackupFailureResult<BackupMetadataEntity>(
        CorruptedBackupFailure(e.message),
      );
    } catch (e) {
      return BackupFailureResult<BackupMetadataEntity>(
        DatabaseFailure('Gagal memulihkan database lokal: $e'),
      );
    }
  }

  @override
  Future<BackupResult<List<BackupMetadataEntity>>> listLocalBackups() async {
    try {
      final files = await _fileSystemDataSource.listLocalBackupFiles();
      final items = <BackupMetadataEntity>[];

      for (final file in files) {
        try {
          final bytes =
              await _fileSystemDataSource.readBackupBytes(file.filePath);
          final header = SvrxbkCodec.inspectHeader(bytes);
          items.add(
            BackupMetadataEntity(
              schemaVersion: 0,
              createdAtUtc: file.modifiedAtUtc,
              appVersion: _appVersion,
              deviceHint: 'Local File',
              tableCounts: const <String, int>{},
              checksumSha256: file.checksumSha256,
              fileSizeBytes: file.fileSizeBytes,
              isEncrypted: header.isEncrypted,
              fileName: file.fileName,
              filePath: file.filePath,
            ),
          );
        } on SvrxbkFormatException {
          // Skip corrupted files when listing local backup history.
        }
      }

      return BackupSuccess<List<BackupMetadataEntity>>(items);
    } catch (e) {
      return BackupFailureResult<List<BackupMetadataEntity>>(
        DatabaseFailure('Gagal membaca daftar backup lokal: $e'),
      );
    }
  }

  @override
  Future<BackupResult<void>> shareLocalBackup(String filePath) async {
    try {
      await _fileSystemDataSource.shareBackupFile(filePath);
      return const BackupSuccess<void>(null);
    } catch (e) {
      return BackupFailureResult<void>(
        UnexpectedFailure('Gagal membagikan file backup: $e'),
      );
    }
  }

  @override
  Future<BackupResult<String?>> pickBackupFile() async {
    try {
      final picked = await _fileSystemDataSource.pickBackupFileViaSaf();
      return BackupSuccess<String?>(picked);
    } catch (e) {
      return BackupFailureResult<String?>(
        UnexpectedFailure('Gagal membuka pemilih file backup: $e'),
      );
    }
  }

  @override
  Future<BackupResult<BackupSnapshotEntity>> uploadEncryptedBackup({
    required String filePath,
    required int schemaVersion,
    required String deviceHint,
  }) async {
    final remote = _remoteDataSource;
    if (remote == null) {
      return const BackupFailureResult<BackupSnapshotEntity>(
        ServerFailure('Cloud Vault remote datasource belum terkonfigurasi.'),
      );
    }

    try {
      final bytes = await _fileSystemDataSource.readBackupBytes(filePath);
      final metrics = await _fileSystemDataSource.inspectFileMetrics(filePath);
      final header = SvrxbkCodec.inspectHeader(bytes);

      // Zero-Knowledge client-side guard: strictly reject unencrypted (0x00) uploads.
      if (!header.isEncrypted) {
        return const BackupFailureResult<BackupSnapshotEntity>(
          CloudEncryptionRequiredFailure(),
        );
      }

      final model = await remote.uploadSnapshot(
        bytes: bytes,
        fileName: metrics.fileName,
        schemaVersion: schemaVersion,
        deviceHint: deviceHint,
      );
      return BackupSuccess<BackupSnapshotEntity>(model.toEntity());
    } on SvrxbkFormatException catch (e) {
      return BackupFailureResult<BackupSnapshotEntity>(
        CorruptedBackupFailure(e.message),
      );
    } on DioException catch (e) {
      return BackupFailureResult<BackupSnapshotEntity>(
        ServerFailure('Upload Cloud Vault gagal: ${e.message ?? e.type.name}'),
      );
    } catch (e) {
      return BackupFailureResult<BackupSnapshotEntity>(
        ServerFailure('Upload Cloud Vault gagal: $e'),
      );
    }
  }

  @override
  Future<BackupResult<List<BackupSnapshotEntity>>> listCloudSnapshots() async {
    final remote = _remoteDataSource;
    if (remote == null) {
      return const BackupFailureResult<List<BackupSnapshotEntity>>(
        ServerFailure('Cloud Vault remote datasource belum terkonfigurasi.'),
      );
    }

    try {
      final models = await remote.listSnapshots();
      return BackupSuccess<List<BackupSnapshotEntity>>(
        models.map((BackupSnapshotModel m) => m.toEntity()).toList(),
      );
    } on DioException catch (e) {
      return BackupFailureResult<List<BackupSnapshotEntity>>(
        ServerFailure(
          'Gagal memuat snapshot Cloud Vault: ${e.message ?? e.type.name}',
        ),
      );
    } catch (e) {
      return BackupFailureResult<List<BackupSnapshotEntity>>(
        ServerFailure('Gagal memuat snapshot Cloud Vault: $e'),
      );
    }
  }

  @override
  Future<BackupResult<String>> downloadCloudSnapshot({
    required String snapshotId,
    String? expectedSha256,
  }) async {
    final remote = _remoteDataSource;
    if (remote == null) {
      return const BackupFailureResult<String>(
        ServerFailure('Cloud Vault remote datasource belum terkonfigurasi.'),
      );
    }

    try {
      final downloaded = await remote.downloadSnapshot(snapshotId);
      final actualSha = _fileSystemDataSource.computeSha256Hex(downloaded.bytes);

      final serverSha = downloaded.serverSha256?.toLowerCase();
      if (serverSha != null && serverSha != actualSha.toLowerCase()) {
        return const BackupFailureResult<String>(
          CorruptedBackupFailure(
            'Checksum SHA-256 snapshot tidak cocok dengan header X-Backup-SHA256.',
          ),
        );
      }

      final expected = expectedSha256?.trim().toLowerCase();
      if (expected != null &&
          expected.isNotEmpty &&
          expected != actualSha.toLowerCase()) {
        return const BackupFailureResult<String>(
          CorruptedBackupFailure(
            'Checksum SHA-256 file unduhan tidak cocok dengan metadata snapshot.',
          ),
        );
      }

      // Validate binary magic header before saving locally.
      SvrxbkCodec.inspectHeader(downloaded.bytes);

      final saved = await _fileSystemDataSource.writeBackupBytes(
        bytes: downloaded.bytes,
        fileName: downloaded.fileName,
      );
      return BackupSuccess<String>(saved.filePath);
    } on SvrxbkFormatException catch (e) {
      return BackupFailureResult<String>(CorruptedBackupFailure(e.message));
    } on DioException catch (e) {
      return BackupFailureResult<String>(
        ServerFailure(
          'Gagal mengunduh snapshot Cloud Vault: ${e.message ?? e.type.name}',
        ),
      );
    } catch (e) {
      return BackupFailureResult<String>(
        ServerFailure('Gagal mengunduh snapshot Cloud Vault: $e'),
      );
    }
  }

  @override
  Future<BackupResult<void>> deleteCloudSnapshot(String snapshotId) async {
    final remote = _remoteDataSource;
    if (remote == null) {
      return const BackupFailureResult<void>(
        ServerFailure('Cloud Vault remote datasource belum terkonfigurasi.'),
      );
    }

    try {
      await remote.deleteSnapshot(snapshotId);
      return const BackupSuccess<void>(null);
    } on DioException catch (e) {
      return BackupFailureResult<void>(
        ServerFailure(
          'Gagal menghapus snapshot Cloud Vault: ${e.message ?? e.type.name}',
        ),
      );
    } catch (e) {
      return BackupFailureResult<void>(
        ServerFailure('Gagal menghapus snapshot Cloud Vault: $e'),
      );
    }
  }
}
