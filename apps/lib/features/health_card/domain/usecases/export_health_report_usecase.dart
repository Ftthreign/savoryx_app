import 'package:injectable/injectable.dart';
import 'package:savoryx/features/health_card/domain/entities/report_export_entity.dart';
import 'package:savoryx/features/health_card/domain/repositories/report_export_gateway.dart';

/// Single-responsibility use case validating captured raster data and exporting
/// the Executive Health Card as PNG or single-page PDF.
@lazySingleton
class ExportHealthReportUseCase {
  const ExportHealthReportUseCase(this._gateway);

  final ReportExportGateway _gateway;

  Future<ReportExportResult> call(ReportExportRequest request) {
    if (request.imageWidth <= 0 || request.imageHeight <= 0) {
      throw ArgumentError('Captured image dimensions must be positive.');
    }
    if (request.format == ReportExportFormat.png && request.pngBytes.isEmpty) {
      throw ArgumentError('PNG byte buffer cannot be empty.');
    }
    if (request.format == ReportExportFormat.pdf && request.rgbaBytes.isEmpty) {
      throw ArgumentError('RGBA pixel buffer cannot be empty for PDF export.');
    }
    return _gateway.exportReport(request);
  }
}
