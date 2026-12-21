import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/utils/cost_per_use_calculator.dart';

void main() {
  group('CostPerUseCalculator Pure Integer Math Tests (Task #111)', () {
    test('computes deterministic cost per use with half-up rounding and zero-guard',
        () {
      expect(
        CostPerUseCalculator.costPerUseMinorUnits(
          purchasePriceMinorUnits: 1200000,
          usageCount: 30,
        ),
        equals(40000),
      );
      expect(
        CostPerUseCalculator.costPerUseMinorUnits(
          purchasePriceMinorUnits: 100,
          usageCount: 3,
        ),
        equals(33),
      );
      expect(
        CostPerUseCalculator.costPerUseMinorUnits(
          purchasePriceMinorUnits: 500000,
          usageCount: 0,
        ),
        equals(500000),
      );
      expect(
        CostPerUseCalculator.costPerUseMinorUnits(
          purchasePriceMinorUnits: 0,
          usageCount: 10,
        ),
        equals(0),
      );
    });

    test('computes cost per day owned accurately', () {
      final purchasedAt = DateTime.utc(2026, 12, 1);
      final ref = DateTime.utc(2026, 12, 10); // 10 calendar days inclusive
      expect(
        CostPerUseCalculator.costPerDayOwnedMinorUnits(
          purchasePriceMinorUnits: 1000000,
          purchasedAtUtc: purchasedAt,
          referenceUtc: ref,
        ),
        equals(100000),
      );
    });

    test('computes satisfaction rate in basis points without floating point', () {
      expect(
        CostPerUseCalculator.satisfactionRateBasisPoints(
          satisfiedCount: 3,
          totalAuditedCount: 4,
        ),
        equals(7500),
      );
      expect(
        CostPerUseCalculator.satisfactionRateBasisPoints(
          satisfiedCount: 0,
          totalAuditedCount: 0,
        ),
        equals(0),
      );
    });
  });
}
