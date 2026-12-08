import 'package:savoryx/core/utils/financial_math.dart';

/// Qualitative spending velocity status derived strictly from deterministic
/// basis-point comparison of actual spend against prorated time elapsed.
enum SpendingPaceStatus {
  /// Spending pace <= 85% of prorated budget (`<= 8500` bps) and remaining >= 0.
  onTrack,

  /// Spending pace > 85% and <= 100% (`8501..10000` bps) and remaining >= 0.
  caution,

  /// Spending pace > 100% (`> 10000` bps) or remaining budget is negative.
  overspending,
}

/// Immutable output of deterministic monthly rollover computation.
class BudgetRolloverResult {
  const BudgetRolloverResult({
    required this.baseAllocated,
    required this.priorAllocated,
    required this.priorSpent,
    required this.rawVariance,
    required this.appliedRollover,
    required this.effectiveBudget,
    required this.isDeficitOverflow,
  });

  final BigInt baseAllocated;
  final BigInt priorAllocated;
  final BigInt priorSpent;

  /// `priorAllocated - priorSpent` (positive = surplus, negative = deficit).
  final BigInt rawVariance;

  /// Variance actually carried forward into the new month after optional surplus cap.
  final BigInt appliedRollover;

  /// Effective spending limit (`max(0, baseAllocated + appliedRollover)`).
  final BigInt effectiveBudget;

  /// True when `baseAllocated + appliedRollover < 0` (deficit absorbed entire base).
  final bool isDeficitOverflow;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BudgetRolloverResult &&
        other.baseAllocated == baseAllocated &&
        other.priorAllocated == priorAllocated &&
        other.priorSpent == priorSpent &&
        other.rawVariance == rawVariance &&
        other.appliedRollover == appliedRollover &&
        other.effectiveBudget == effectiveBudget &&
        other.isDeficitOverflow == isDeficitOverflow;
  }

  @override
  int get hashCode => Object.hash(
        baseAllocated,
        priorAllocated,
        priorSpent,
        rawVariance,
        appliedRollover,
        effectiveBudget,
        isDeficitOverflow,
      );
}

/// Immutable output of daily Safe-to-Spend runway and velocity gauge computation.
class DailyRunwayResult {
  const DailyRunwayResult({
    required this.effectiveBudget,
    required this.currentSpent,
    required this.remainingBudget,
    required this.dailySafeToSpend,
    required this.remainingDaysInMonth,
    required this.elapsedDaysInMonth,
    required this.totalDaysInMonth,
    required this.spendingPaceBasisPoints,
    required this.paceStatus,
  });

  final BigInt effectiveBudget;
  final BigInt currentSpent;
  final BigInt remainingBudget;
  final BigInt dailySafeToSpend;
  final int remainingDaysInMonth;
  final int elapsedDaysInMonth;
  final int totalDaysInMonth;

  /// Prorated velocity in basis points (`10000` == `100.00%` of expected prorated spend).
  final int spendingPaceBasisPoints;
  final SpendingPaceStatus paceStatus;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DailyRunwayResult &&
        other.effectiveBudget == effectiveBudget &&
        other.currentSpent == currentSpent &&
        other.remainingBudget == remainingBudget &&
        other.dailySafeToSpend == dailySafeToSpend &&
        other.remainingDaysInMonth == remainingDaysInMonth &&
        other.elapsedDaysInMonth == elapsedDaysInMonth &&
        other.totalDaysInMonth == totalDaysInMonth &&
        other.spendingPaceBasisPoints == spendingPaceBasisPoints &&
        other.paceStatus == paceStatus;
  }

  @override
  int get hashCode => Object.hash(
        effectiveBudget,
        currentSpent,
        remainingBudget,
        dailySafeToSpend,
        remainingDaysInMonth,
        elapsedDaysInMonth,
        totalDaysInMonth,
        spendingPaceBasisPoints,
        paceStatus,
      );
}

/// Pure, deterministic integer/`BigInt` engine for monthly rolling budget
/// carry-forward (surplus/deficit) and daily Safe-to-Spend runway calculations.
abstract final class BudgetRolloverEngine {
  static const int onTrackMaxBasisPoints = 8500;
  static const int cautionMaxBasisPoints = FinancialMath.basisPointsScale;

  /// Computes surplus/deficit rollover from prior period into [baseAllocated],
  /// optionally capping positive surplus carry-forward at [maxSurplusCarryForward].
  static BudgetRolloverResult computeRollover({
    required BigInt baseAllocated,
    required BigInt priorAllocated,
    required BigInt priorSpent,
    BigInt? maxSurplusCarryForward,
  }) {
    if (baseAllocated < BigInt.zero) {
      throw ArgumentError.value(
        baseAllocated,
        'baseAllocated',
        'Base budget allocation cannot be negative.',
      );
    }
    if (priorAllocated < BigInt.zero) {
      throw ArgumentError.value(
        priorAllocated,
        'priorAllocated',
        'Prior allocated amount cannot be negative.',
      );
    }
    if (priorSpent < BigInt.zero) {
      throw ArgumentError.value(
        priorSpent,
        'priorSpent',
        'Prior spent amount cannot be negative.',
      );
    }
    if (maxSurplusCarryForward != null && maxSurplusCarryForward < BigInt.zero) {
      throw ArgumentError.value(
        maxSurplusCarryForward,
        'maxSurplusCarryForward',
        'Surplus cap cannot be negative.',
      );
    }

    final BigInt rawVariance = priorAllocated - priorSpent;
    BigInt appliedRollover = rawVariance;
    if (maxSurplusCarryForward != null &&
        rawVariance > BigInt.zero &&
        rawVariance > maxSurplusCarryForward) {
      appliedRollover = maxSurplusCarryForward;
    }

    final BigInt rawEffective = baseAllocated + appliedRollover;
    final bool isDeficitOverflow = rawEffective < BigInt.zero;
    final BigInt effectiveBudget =
        isDeficitOverflow ? BigInt.zero : rawEffective;

    return BudgetRolloverResult(
      baseAllocated: baseAllocated,
      priorAllocated: priorAllocated,
      priorSpent: priorSpent,
      rawVariance: rawVariance,
      appliedRollover: appliedRollover,
      effectiveBudget: effectiveBudget,
      isDeficitOverflow: isDeficitOverflow,
    );
  }

  /// Computes daily Safe-to-Spend allowance and prorated spending pace using
  /// pure `BigInt` arithmetic without floating-point rounding.
  static DailyRunwayResult computeDailySafeToSpend({
    required BigInt effectiveBudget,
    required BigInt currentSpent,
    required int remainingDaysInMonth,
    int? totalDaysInMonth,
    DateTime? referenceDate,
  }) {
    if (effectiveBudget < BigInt.zero) {
      throw ArgumentError.value(
        effectiveBudget,
        'effectiveBudget',
        'Effective budget cannot be negative.',
      );
    }
    if (currentSpent < BigInt.zero) {
      throw ArgumentError.value(
        currentSpent,
        'currentSpent',
        'Current spent cannot be negative.',
      );
    }
    if (remainingDaysInMonth < 1) {
      throw ArgumentError.value(
        remainingDaysInMonth,
        'remainingDaysInMonth',
        'Remaining days in month must be at least 1.',
      );
    }

    final int effectiveTotalDays = totalDaysInMonth ??
        (referenceDate != null
            ? computeTotalDaysInMonth(referenceDate)
            : (remainingDaysInMonth > 30 ? remainingDaysInMonth : 30));

    final int clampedRemaining = remainingDaysInMonth > effectiveTotalDays
        ? effectiveTotalDays
        : remainingDaysInMonth;
    final int elapsedDays = (effectiveTotalDays - clampedRemaining + 1)
        .clamp(1, effectiveTotalDays);

    final BigInt remainingBudget = effectiveBudget - currentSpent;
    final BigInt dailySafeToSpend = remainingBudget > BigInt.zero
        ? remainingBudget ~/ BigInt.from(clampedRemaining)
        : BigInt.zero;

    final int paceBasisPoints = _computePaceBasisPoints(
      effectiveBudget: effectiveBudget,
      currentSpent: currentSpent,
      elapsedDays: elapsedDays,
      totalDays: effectiveTotalDays,
    );

    final SpendingPaceStatus paceStatus;
    if (remainingBudget < BigInt.zero ||
        paceBasisPoints > cautionMaxBasisPoints) {
      paceStatus = SpendingPaceStatus.overspending;
    } else if (paceBasisPoints > onTrackMaxBasisPoints) {
      paceStatus = SpendingPaceStatus.caution;
    } else {
      paceStatus = SpendingPaceStatus.onTrack;
    }

    return DailyRunwayResult(
      effectiveBudget: effectiveBudget,
      currentSpent: currentSpent,
      remainingBudget: remainingBudget,
      dailySafeToSpend: dailySafeToSpend,
      remainingDaysInMonth: clampedRemaining,
      elapsedDaysInMonth: elapsedDays,
      totalDaysInMonth: effectiveTotalDays,
      spendingPaceBasisPoints: paceBasisPoints,
      paceStatus: paceStatus,
    );
  }

  /// Returns total calendar days in the month of [referenceDate].
  static int computeTotalDaysInMonth(DateTime referenceDate) {
    return DateTime.utc(referenceDate.year, referenceDate.month + 1, 0).day;
  }

  /// Returns remaining days in the month inclusive of [referenceDate.day],
  /// guaranteeing a minimum of `1` on the final day of any month.
  static int computeRemainingDaysInMonth(DateTime referenceDate) {
    final totalDays = computeTotalDaysInMonth(referenceDate);
    final remaining = totalDays - referenceDate.day + 1;
    return remaining < 1 ? 1 : remaining;
  }

  static int _computePaceBasisPoints({
    required BigInt effectiveBudget,
    required BigInt currentSpent,
    required int elapsedDays,
    required int totalDays,
  }) {
    if (effectiveBudget == BigInt.zero) {
      return currentSpent > BigInt.zero
          ? cautionMaxBasisPoints * 2
          : 0;
    }
    final BigInt scale = BigInt.from(FinancialMath.basisPointsScale);
    final BigInt numerator =
        currentSpent * BigInt.from(totalDays) * scale;
    final BigInt denominator = effectiveBudget * BigInt.from(elapsedDays);
    final BigInt bps = numerator ~/ denominator;
    return bps.isValidInt ? bps.toInt() : 999999;
  }
}
