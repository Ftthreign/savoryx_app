import 'package:injectable/injectable.dart';
import 'package:savoryx/features/analytics/domain/entities/analytics_entity.dart';
import 'package:savoryx/features/analytics/domain/repositories/analytics_repository.dart';

/// Single-responsibility use case fetching burn rate & savings velocity metrics.
@lazySingleton
class GetFinancialVelocityUseCase {
  const GetFinancialVelocityUseCase(this._repository);

  final AnalyticsRepository _repository;

  Future<FinancialVelocityEntity> call(AnalyticsPeriod period) {
    return _repository.getFinancialVelocity(period);
  }
}
