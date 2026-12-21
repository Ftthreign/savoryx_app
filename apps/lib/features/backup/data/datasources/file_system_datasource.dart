import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Metadata describing a `.svrxbk` file stored on the local device filesystem.
final class LocalBackupFileInfo {
  const LocalBackupFileInfo({
    required this.filePath,
    required this.fileName,
    required this.fileSizeBytes,
    required this.checksumSha256,
    required this.modifiedAtUtc,
  });

  final String filePath;
  final String fileName;
  final int fileSizeBytes;
  final String checksumSha256;
  final DateTime modifiedAtUtc;
}

/// Manages local `.svrxbk` archive persistence in the application documents
/// directory, SHA-256 integrity hashing, native Android Sharesheet export, and
/// Storage Access Framework (SAF) file picking.
class FileSystemDataSource {
  FileSystemDataSource({
    Future<Directory> Function()? backupDirectoryProvider,
    MethodChannel exportChannel = const MethodChannel(exportChannelName),
    MethodChannel backupIntentChannel =
        const MethodChannel(backupIntentChannelName),
    DateTime Function()? clock,
  })  : _backupDirectoryProvider =
            backupDirectoryProvider ?? _defaultBackupDirectory,
        _exportChannel = exportChannel,
        _backupIntentChannel = backupIntentChannel,
        _clock = clock ?? DateTime.now;

  static const String backupExtension = '.svrxbk';
  static const String backupMimeType = 'application/x-savoryx-backup';
  static const String exportChannelName = 'com.savoryx/export';
  static const String backupIntentChannelName = 'com.savoryx/backup_intent';

  static final RegExp _unsafeFileNameChars = RegExp(r'[^A-Za-z0-9._-]');

  final Future<Directory> Function() _backupDirectoryProvider;
  final MethodChannel _exportChannel;
  final MethodChannel _backupIntentChannel;
  final DateTime Function() _clock;

  static Future<Directory> _defaultBackupDirectory() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final backupDir = Directory(p.join(docsDir.path, 'savoryx_backups'));
    if (!backupDir.existsSync()) {
      await backupDir.create(recursive: true);
    }
    return backupDir;
  }

  /// Generates a deterministic UTC filename: `savoryx_backup_YYYYMMDD_HHmmss.svrxbk`.
  String buildBackupFileName([DateTime? timestampUtc]) {
    final dt = (timestampUtc ?? _clock()).toUtc();
    final yyyy = dt.year.toString().padLeft(4, '0');
    final mm = dt.month.toString().padLeft(2, '0');
    final dd = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    final sec = dt.second.toString().padLeft(2, '0');
    return 'savoryx_backup_$yyyy$mm${dd}_$hh$min$sec$backupExtension';
  }

  /// Computes lowercase hex SHA-256 digest of [bytes].
  String computeSha256Hex(Uint8List bytes) => sha256.convert(bytes).toString();

  /// Persists `.svrxbk` binary [bytes] to the local backups directory and
  /// returns its path, size, and SHA-256 checksum.
  Future<LocalBackupFileInfo> writeBackupBytes({
    required Uint8List bytes,
    String? fileName,
  }) async {
    final dir = await _backupDirectoryProvider();
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }

    final safeName = _sanitizeFileName(fileName ?? buildBackupFileName());
    final targetPath = p.join(dir.path, safeName);
    final file = File(targetPath);
    await file.writeAsBytes(bytes, flush: true);

    final stat = await file.stat();
    return LocalBackupFileInfo(
      filePath: file.path,
      fileName: safeName,
      fileSizeBytes: bytes.length,
      checksumSha256: computeSha256Hex(bytes),
      modifiedAtUtc: stat.modified.toUtc(),
    );
  }

  /// Reads raw bytes from an existing `.svrxbk` file path.
  Future<Uint8List> readBackupBytes(String filePath) async {
    final file = File(filePath);
    if (!file.existsSync()) {
      throw FileSystemException('Backup file does not exist.', filePath);
    }
    return file.readAsBytes();
  }

  /// Computes size, SHA-256 digest, and modification timestamp for [filePath].
  Future<LocalBackupFileInfo> inspectFileMetrics(String filePath) async {
    final file = File(filePath);
    if (!file.existsSync()) {
      throw FileSystemException('Backup file does not exist.', filePath);
    }
    final bytes = await file.readAsBytes();
    final stat = await file.stat();
    return LocalBackupFileInfo(
      filePath: file.path,
      fileName: p.basename(file.path),
      fileSizeBytes: bytes.length,
      checksumSha256: computeSha256Hex(bytes),
      modifiedAtUtc: stat.modified.toUtc(),
    );
  }

  /// Lists all `.svrxbk` archives in the local backups directory, newest first.
  Future<List<LocalBackupFileInfo>> listLocalBackupFiles() async {
    final dir = await _backupDirectoryProvider();
    if (!dir.existsSync()) {
      return <LocalBackupFileInfo>[];
    }

    final files = <LocalBackupFileInfo>[];
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is File && entity.path.toLowerCase().endsWith(backupExtension)) {
        final info = await inspectFileMetrics(entity.path);
        files.add(info);
      }
    }

    files.sort(
      (LocalBackupFileInfo a, LocalBackupFileInfo b) =>
          b.modifiedAtUtc.compareTo(a.modifiedAtUtc),
    );
    return files;
  }

  Future<void> deleteBackupFile(String filePath) async {
    final file = File(filePath);
    if (file.existsSync()) {
      await file.delete();
    }
  }

  /// Opens the native Android Sharesheet via `com.savoryx/export` (`shareFile`).
  Future<String?> shareBackupFile(String filePath) async {
    final bytes = await readBackupBytes(filePath);
    final fileName = _sanitizeFileName(p.basename(filePath));
    return _exportChannel.invokeMethod<String>(
      'shareFile',
      <String, Object>{
        'fileName': fileName,
        'mimeType': backupMimeType,
        'bytes': bytes,
      },
    );
  }

  /// Exports a `.svrxbk` file to `Downloads/Savoryx/` via `com.savoryx/export`.
  Future<String?> exportBackupToDownloads(String filePath) async {
    final bytes = await readBackupBytes(filePath);
    final fileName = _sanitizeFileName(p.basename(filePath));
    return _exportChannel.invokeMethod<String>(
      'saveFile',
      <String, Object>{
        'fileName': fileName,
        'mimeType': backupMimeType,
        'bytes': bytes,
      },
    );
  }

  /// Launches the Android Storage Access Framework (SAF) document picker for
  /// `.svrxbk` files via `com.savoryx/backup_intent`. Returns null on cancel
  /// or unsupported platforms.
  Future<String?> pickBackupFileViaSaf() async {
    try {
      return await _backupIntentChannel.invokeMethod<String>('pickBackupFile');
    } on MissingPluginException {
      return null;
    }
  }

  String _sanitizeFileName(String rawName) {
    final base = p.basename(rawName).trim();
    final cleaned = base.replaceAll(_unsafeFileNameChars, '_');
    if (cleaned.isEmpty) {
      return buildBackupFileName();
    }
    return cleaned.toLowerCase().endsWith(backupExtension)
        ? cleaned
        : '$cleaned$backupExtension';
  }
}
