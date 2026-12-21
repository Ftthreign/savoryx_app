import 'package:savoryx/core/utils/financial_math.dart';

/// Deterministic zero-floating-point calculator for Cost-per-Use and
/// 14-Day Regret Audit satisfaction metrics.
abstract final class CostPerUseCalculator {
  /// Returns integer minor-unit cost per single use (`purchasePrice / max(usageCount, 1)`).
  static int costPerUseMinorUnits({
    required int purchasePriceMinorUnits,
    required int usageCount,
  }) {
    if (purchasePriceMinorUnits <= 0) {
      return 0;
    }
    final int safeUses = usageCount > 0 ? usageCount : 1;
    return FinancialMath.divide(
      purchasePriceMinorUnits,
      safeUses,
      mode: RoundingMode.halfUp,
    );
  }

  /// Returns integer minor-unit cost per calendar day owned (minimum 1 day).
  static int costPerDayOwnedMinorUnits({
    required int purchasePriceMinorUnits,
    required DateTime purchasedAtUtc,
    DateTime? referenceUtc,
  }) {
    if (purchasePriceMinorUnits <= 0) {
      return 0;
    }
    final DateTime ref = (referenceUtc ?? DateTime.now()).toUtc();
    final int rawDays = ref.difference(purchasedAtUtc.toUtc()).inDays + 1;
    final int safeDays = rawDays > 0 ? rawDays : 1;
    return FinancialMath.divide(
      purchasePriceMinorUnits,
      safeDays,
      mode: RoundingMode.halfUp,
    );
  }

  /// Computes satisfaction ratio in integer basis points (`0..10000`).
  static int satisfactionRateBasisPoints({
    required int satisfiedCount,
    required int totalAuditedCount,
  }) {
    if (totalAuditedCount <= 0 || satisfiedCount <= 0) {
      return 0;
    }
    return FinancialMath.multiplyAndDivide(
      satisfiedCount,
      FinancialMath.basisPointsScale,
      totalAuditedCount,
    ).clamp(0, FinancialMath.basisPointsScale);
  }
}
