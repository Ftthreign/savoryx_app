import 'package:injectable/injectable.dart';
import 'package:savoryx/features/health_card/data/datasources/health_card_local_datasource.dart';
import 'package:savoryx/features/health_card/domain/entities/executive_health_entity.dart';
import 'package:savoryx/features/health_card/domain/repositories/health_card_repository.dart';

/// Concrete offline-first Drift implementation of [HealthCardRepository].
@LazySingleton(as: HealthCardRepository)
class HealthCardRepositoryImpl implements HealthCardRepository {
  const HealthCardRepositoryImpl(this._localDataSource);

  final HealthCardLocalDataSource _localDataSource;

  @override
  Stream<HealthRawInputs> watchMonthlyHealthInputs({
    DateTime? referenceDateUtc,
  }) {
    return _localDataSource.watchMonthlyHealthInputs(
      referenceDateUtc: referenceDateUtc,
    );
  }

  @override
  Future<HealthRawInputs> getMonthlyHealthInputs({
    DateTime? referenceDateUtc,
  }) {
    return _localDataSource.getMonthlyHealthInputs(
      referenceDateUtc: referenceDateUtc,
    );
  }
}
