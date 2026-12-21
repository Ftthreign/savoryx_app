import 'package:injectable/injectable.dart';
import 'package:savoryx/features/health_card/domain/entities/executive_health_entity.dart';
import 'package:savoryx/features/health_card/domain/repositories/health_card_repository.dart';
import 'package:savoryx/features/health_card/domain/usecases/compute_executive_health_usecase.dart';

/// Single-responsibility use case streaming live monthly [ExecutiveHealthEntity].
@lazySingleton
class WatchExecutiveHealthUseCase {
  const WatchExecutiveHealthUseCase(
    this._repository,
    this._computeExecutiveHealth,
  );

  final HealthCardRepository _repository;
  final ComputeExecutiveHealthUseCase _computeExecutiveHealth;

  Stream<ExecutiveHealthEntity> call({DateTime? referenceDateUtc}) {
    return _repository
        .watchMonthlyHealthInputs(referenceDateUtc: referenceDateUtc)
        .map(_computeExecutiveHealth.call);
  }
}
