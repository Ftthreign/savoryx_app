import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:savoryx/core/error/exceptions.dart';
import 'package:savoryx/core/utils/minimal_pdf_writer.dart';
import 'package:savoryx/features/health_card/domain/entities/report_export_entity.dart';
import 'package:savoryx/features/health_card/domain/repositories/report_export_gateway.dart';

/// Offline export engine converting captured card rasters to PNG or pure-Dart PDF 1.4
/// and bridging to Android's MediaStore / FileProvider share sheet via MethodChannel.
@LazySingleton(as: ReportExportGateway)
class ReportExportEngine implements ReportExportGateway {
  const ReportExportEngine()
      : _channel = const MethodChannel(exportChannelName);

  @visibleForTesting
  const ReportExportEngine.withChannel(MethodChannel channel)
      : _channel = channel;

  static const String exportChannelName = 'com.savoryx/export';

  final MethodChannel _channel;

  static String buildFileName({
    required String periodLabel,
    required ReportExportFormat format,
  }) {
    final String safePeriod = periodLabel
        .trim()
        .replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    final String suffix = safePeriod.isEmpty ? 'report' : safePeriod;
    return 'savoryx_health_card_$suffix.${format.extension}';
  }

  @override
  Future<ReportExportResult> exportReport(ReportExportRequest request) async {
    final Uint8List outputBytes = switch (request.format) {
      ReportExportFormat.png => request.pngBytes,
      ReportExportFormat.pdf => MinimalPdfWriter.buildSinglePageImagePdf(
          rgbaBytes: request.rgbaBytes,
          imageWidth: request.imageWidth,
          imageHeight: request.imageHeight,
        ),
    };

    final String fileName = buildFileName(
      periodLabel: request.periodLabel,
      format: request.format,
    );

    final String method = switch (request.action) {
      ReportExportAction.save => 'saveFile',
      ReportExportAction.share => 'shareFile',
    };

    try {
      final String? resultLocation = await _channel.invokeMethod<String>(
        method,
        <String, Object>{
          'fileName': fileName,
          'mimeType': request.format.mimeType,
          'bytes': outputBytes,
        },
      );

      return ReportExportResult(
        fileName: fileName,
        format: request.format,
        action: request.action,
        byteLength: outputBytes.length,
        savedLocation: resultLocation,
        shared: request.action == ReportExportAction.share,
      );
    } on MissingPluginException {
      throw const DatabaseException(
        'Fitur ekspor hanya tersedia pada perangkat Android.',
        code: 'EXPORT_UNSUPPORTED_PLATFORM',
      );
    } on PlatformException catch (e) {
      throw DatabaseException(
        e.message ?? 'Gagal mengekspor laporan kesehatan.',
        code: e.code,
      );
    }
  }
}
