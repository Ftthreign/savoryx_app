import 'package:equatable/equatable.dart';

/// Immutable domain representation of a local `.svrxbk` backup archive's
/// metadata, integrity checksum, and extracted table statistics.
final class BackupMetadataEntity extends Equatable {
  BackupMetadataEntity({
    required this.schemaVersion,
    required this.createdAtUtc,
    required this.appVersion,
    required this.deviceHint,
    required Map<String, int> tableCounts,
    required this.checksumSha256,
    required this.fileSizeBytes,
    required this.isEncrypted,
    required this.fileName,
    this.filePath,
  }) : tableCounts = Map<String, int>.unmodifiable(tableCounts);

  final int schemaVersion;
  final DateTime createdAtUtc;
  final String appVersion;
  final String deviceHint;
  final Map<String, int> tableCounts;
  final String checksumSha256;
  final int fileSizeBytes;
  final bool isEncrypted;
  final String fileName;
  final String? filePath;

  /// Sum of all ledger records captured across backed-up Drift tables.
  int get totalRecords =>
      tableCounts.values.fold<int>(0, (int sum, int count) => sum + count);

  BackupMetadataEntity copyWith({
    int? schemaVersion,
    DateTime? createdAtUtc,
    String? appVersion,
    String? deviceHint,
    Map<String, int>? tableCounts,
    String? checksumSha256,
    int? fileSizeBytes,
    bool? isEncrypted,
    String? fileName,
    String? filePath,
  }) {
    return BackupMetadataEntity(
      schemaVersion: schemaVersion ?? this.schemaVersion,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      appVersion: appVersion ?? this.appVersion,
      deviceHint: deviceHint ?? this.deviceHint,
      tableCounts: tableCounts ?? this.tableCounts,
      checksumSha256: checksumSha256 ?? this.checksumSha256,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      isEncrypted: isEncrypted ?? this.isEncrypted,
      fileName: fileName ?? this.fileName,
      filePath: filePath ?? this.filePath,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        schemaVersion,
        createdAtUtc,
        appVersion,
        deviceHint,
        tableCounts,
        checksumSha256,
        fileSizeBytes,
        isEncrypted,
        fileName,
        filePath,
      ];
}
