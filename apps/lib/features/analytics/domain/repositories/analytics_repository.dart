import 'package:savoryx/features/analytics/domain/entities/analytics_entity.dart';

/// Pure domain contract for reactive offline financial analytics aggregation.
abstract class AnalyticsRepository {
  /// Streams category spending breakdown and velocity metrics for [period].
  Stream<AnalyticsSummaryEntity> watchAnalyticsSummary(AnalyticsPeriod period);

  /// Computes a snapshot of burn rate velocity and savings ratio for [period].
  Future<FinancialVelocityEntity> getFinancialVelocity(AnalyticsPeriod period);
}
