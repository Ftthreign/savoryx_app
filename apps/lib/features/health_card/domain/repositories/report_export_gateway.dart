import 'package:savoryx/features/health_card/domain/entities/report_export_entity.dart';

/// Pure domain gateway abstracting platform save/share operations for health reports.
abstract class ReportExportGateway {
  Future<ReportExportResult> exportReport(ReportExportRequest request);
}
