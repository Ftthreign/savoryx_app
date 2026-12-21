import 'package:savoryx/features/health_card/domain/entities/executive_health_entity.dart';

/// Pure domain contract providing offline local inputs for monthly health evaluation.
abstract class HealthCardRepository {
  /// Continuously watches aggregated financial inputs for the target month.
  Stream<HealthRawInputs> watchMonthlyHealthInputs({
    DateTime? referenceDateUtc,
  });

  /// Fetches a single deterministic snapshot of financial inputs for evaluation.
  Future<HealthRawInputs> getMonthlyHealthInputs({
    DateTime? referenceDateUtc,
  });
}
