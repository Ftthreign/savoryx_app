import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:savoryx/features/backup/data/models/backup_snapshot_model.dart';

/// Binary download response from Cloud Vault along with the server's
/// `X-Backup-SHA256` integrity header.
final class DownloadedCloudBackup {
  const DownloadedCloudBackup({
    required this.bytes,
    required this.fileName,
    this.serverSha256,
  });

  final Uint8List bytes;
  final String fileName;
  final String? serverSha256;
}

/// Remote API contract for Zero-Knowledge Cloud Vault snapshot operations.
abstract interface class CloudBackupRemoteDataSource {
  Future<BackupSnapshotModel> uploadSnapshot({
    required Uint8List bytes,
    required String fileName,
    required int schemaVersion,
    required String deviceHint,
  });

  Future<List<BackupSnapshotModel>> listSnapshots();

  Future<DownloadedCloudBackup> downloadSnapshot(String snapshotId);

  Future<void> deleteSnapshot(String snapshotId);
}

/// Production [CloudBackupRemoteDataSource] backed by [Dio].
class DioCloudBackupRemoteDataSource implements CloudBackupRemoteDataSource {
  DioCloudBackupRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<BackupSnapshotModel> uploadSnapshot({
    required Uint8List bytes,
    required String fileName,
    required int schemaVersion,
    required String deviceHint,
  }) async {
    final formData = FormData.fromMap(<String, Object?>{
      'file': MultipartFile.fromBytes(
        bytes,
        filename: fileName,
      ),
      'schema_version': schemaVersion.toString(),
      'device_hint': deviceHint,
    });

    final response = await _dio.post<Object?>(
      '/api/v1/backups/upload',
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );

    final body = response.data;
    if (body is Map<String, Object?>) {
      final nested = body['data'];
      if (nested is Map<String, Object?>) {
        return BackupSnapshotModel.fromJson(nested);
      }
      return BackupSnapshotModel.fromJson(body);
    }
    throw DioException(
      requestOptions: response.requestOptions,
      message: 'Unexpected upload snapshot response payload.',
    );
  }

  @override
  Future<List<BackupSnapshotModel>> listSnapshots() async {
    final response = await _dio.get<Object?>('/api/v1/backups/snapshots');
    final body = response.data;

    final List<Object?> rawItems;
    if (body is List<Object?>) {
      rawItems = body;
    } else if (body is Map<String, Object?>) {
      final candidate = body['snapshots'] ?? body['data'];
      rawItems = candidate is List<Object?> ? candidate : <Object?>[];
    } else {
      rawItems = <Object?>[];
    }

    return rawItems
        .whereType<Map<String, Object?>>()
        .map(BackupSnapshotModel.fromJson)
        .toList();
  }

  @override
  Future<DownloadedCloudBackup> downloadSnapshot(String snapshotId) async {
    final response = await _dio.get<List<int>>(
      '/api/v1/backups/download/$snapshotId',
      options: Options(responseType: ResponseType.bytes),
    );

    final rawBytes = response.data;
    if (rawBytes == null || rawBytes.isEmpty) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'Empty binary payload returned from Cloud Vault.',
      );
    }

    final headerSha = response.headers.value('x-backup-sha256')?.trim();
    return DownloadedCloudBackup(
      bytes: Uint8List.fromList(rawBytes),
      fileName: 'cloud_$snapshotId.svrxbk',
      serverSha256:
          (headerSha != null && headerSha.isNotEmpty) ? headerSha : null,
    );
  }

  @override
  Future<void> deleteSnapshot(String snapshotId) async {
    await _dio.delete<void>('/api/v1/backups/$snapshotId');
  }
}
