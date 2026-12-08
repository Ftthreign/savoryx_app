import 'package:injectable/injectable.dart';
import 'package:savoryx/features/analytics/domain/entities/analytics_entity.dart';
import 'package:savoryx/features/analytics/domain/repositories/analytics_repository.dart';

/// Single-responsibility use case streaming category breakdown and velocity for [period].
@lazySingleton
class WatchCategoryBreakdownUseCase {
  const WatchCategoryBreakdownUseCase(this._repository);

  final AnalyticsRepository _repository;

  Stream<AnalyticsSummaryEntity> call(AnalyticsPeriod period) {
    return _repository.watchAnalyticsSummary(period);
  }
}
