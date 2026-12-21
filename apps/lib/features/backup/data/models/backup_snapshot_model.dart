import 'package:savoryx/features/backup/domain/entities/backup_snapshot_entity.dart';

/// Data transfer object mapping Cloud Vault JSON responses to [BackupSnapshotEntity].
final class BackupSnapshotModel {
  const BackupSnapshotModel({
    required this.id,
    required this.fileName,
    required this.fileSizeBytes,
    required this.schemaVersion,
    required this.checksumSha256,
    required this.deviceHint,
    required this.createdAtUtc,
  });

  final String id;
  final String fileName;
  final int fileSizeBytes;
  final int schemaVersion;
  final String checksumSha256;
  final String deviceHint;
  final DateTime createdAtUtc;

  factory BackupSnapshotModel.fromJson(Map<String, Object?> json) {
    final rawCreated = json['created_at']?.toString() ?? '';
    final parsedDate =
        DateTime.tryParse(rawCreated)?.toUtc() ?? DateTime.now().toUtc();

    return BackupSnapshotModel(
      id: json['id']?.toString() ?? '',
      fileName: json['file_name']?.toString() ?? 'backup.svrxbk',
      fileSizeBytes: _parseInt(json['file_size_bytes']),
      schemaVersion: _parseInt(json['schema_version']),
      checksumSha256: json['checksum_sha256']?.toString() ?? '',
      deviceHint: json['device_hint']?.toString() ?? 'Savoryx Device',
      createdAtUtc: parsedDate,
    );
  }

  BackupSnapshotEntity toEntity() {
    return BackupSnapshotEntity(
      id: id,
      fileName: fileName,
      fileSizeBytes: fileSizeBytes,
      schemaVersion: schemaVersion,
      checksumSha256: checksumSha256,
      deviceHint: deviceHint,
      createdAtUtc: createdAtUtc,
    );
  }

  static int _parseInt(Object? raw) {
    if (raw is int) {
      return raw;
    }
    return int.tryParse(raw?.toString() ?? '') ?? 0;
  }
}
