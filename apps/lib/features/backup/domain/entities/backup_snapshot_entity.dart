import 'package:equatable/equatable.dart';

/// Immutable domain entity representing one encrypted `.svrxbk` snapshot stored
/// in the Zero-Knowledge Cloud Vault (rolling retention: max 3 per user).
final class BackupSnapshotEntity extends Equatable {
  const BackupSnapshotEntity({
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

  BackupSnapshotEntity copyWith({
    String? id,
    String? fileName,
    int? fileSizeBytes,
    int? schemaVersion,
    String? checksumSha256,
    String? deviceHint,
    DateTime? createdAtUtc,
  }) {
    return BackupSnapshotEntity(
      id: id ?? this.id,
      fileName: fileName ?? this.fileName,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      checksumSha256: checksumSha256 ?? this.checksumSha256,
      deviceHint: deviceHint ?? this.deviceHint,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        fileName,
        fileSizeBytes,
        schemaVersion,
        checksumSha256,
        deviceHint,
        createdAtUtc,
      ];
}
