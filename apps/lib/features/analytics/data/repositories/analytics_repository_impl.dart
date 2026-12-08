import 'package:injectable/injectable.dart';
import 'package:savoryx/features/analytics/data/datasources/analytics_local_datasource.dart';
import 'package:savoryx/features/analytics/domain/entities/analytics_entity.dart';
import 'package:savoryx/features/analytics/domain/repositories/analytics_repository.dart';

/// Concrete offline-first implementation of [AnalyticsRepository].
@LazySingleton(as: AnalyticsRepository)
class AnalyticsRepositoryImpl implements AnalyticsRepository {
  const AnalyticsRepositoryImpl(this._localDataSource);

  final AnalyticsLocalDataSource _localDataSource;

  @override
  Stream<AnalyticsSummaryEntity> watchAnalyticsSummary(AnalyticsPeriod period) {
    return _localDataSource.watchAnalyticsSummary(period);
  }

  @override
  Future<FinancialVelocityEntity> getFinancialVelocity(AnalyticsPeriod period) {
    return _localDataSource.getFinancialVelocity(period);
  }
}
