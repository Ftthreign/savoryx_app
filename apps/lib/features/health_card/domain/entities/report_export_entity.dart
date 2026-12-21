import 'dart:typed_data';

/// Supported clean export formats for the 1-page Executive Health Card.
enum ReportExportFormat {
  png,
  pdf;

  String get extension => switch (this) {
        ReportExportFormat.png => 'png',
        ReportExportFormat.pdf => 'pdf',
      };

  String get mimeType => switch (this) {
        ReportExportFormat.png => 'image/png',
        ReportExportFormat.pdf => 'application/pdf',
      };

  String get displayLabel => switch (this) {
        ReportExportFormat.png => 'PNG (Gambar HD)',
        ReportExportFormat.pdf => 'PDF (1 Halaman A4)',
      };
}

/// Destination action chosen by the user for the exported file.
enum ReportExportAction {
  save,
  share,
}

/// Immutable request containing captured raster buffers for export.
class ReportExportRequest {
  const ReportExportRequest({
    required this.pngBytes,
    required this.rgbaBytes,
    required this.imageWidth,
    required this.imageHeight,
    required this.periodLabel,
    required this.format,
    required this.action,
  });

  final Uint8List pngBytes;
  final Uint8List rgbaBytes;
  final int imageWidth;
  final int imageHeight;
  final String periodLabel;
  final ReportExportFormat format;
  final ReportExportAction action;
}

/// Immutable outcome of a completed save or share export operation.
class ReportExportResult {
  const ReportExportResult({
    required this.fileName,
    required this.format,
    required this.action,
    required this.byteLength,
    this.savedLocation,
    this.shared = false,
  });

  final String fileName;
  final ReportExportFormat format;
  final ReportExportAction action;
  final int byteLength;
  final String? savedLocation;
  final bool shared;
}
