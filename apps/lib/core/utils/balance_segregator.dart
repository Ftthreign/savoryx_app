import 'package:savoryx/core/utils/financial_math.dart';

/// Immutable breakdown separating physical account balance from allocated vault funds.
class BalanceSegregationResult {
  const BalanceSegregationResult({
    required this.physicalBalance,
    required this.totalAllocated,
    required this.safeToSpend,
    required this.isOverAllocated,
    required this.deficitAmount,
  });

  final BigInt physicalBalance;
  final BigInt totalAllocated;
  final BigInt safeToSpend;
  final bool isOverAllocated;
  final BigInt deficitAmount;

  /// Returns Safe-to-Spend clamped at zero for spending cap validation.
  BigInt get availableForAllocation =>
      safeToSpend > BigInt.zero ? safeToSpend : BigInt.zero;
}

/// Deterministic pure-integer calculator for Safe-to-Spend vs Physical Balance.
abstract final class BalanceSegregator {
  static BalanceSegregationResult segregate({
    required BigInt physicalBalance,
    required Iterable<BigInt> vaultBalances,
  }) {
    var totalAllocated = BigInt.zero;
    for (final balance in vaultBalances) {
      if (balance < BigInt.zero) {
        throw ArgumentError.value(
          balance,
          'vaultBalances',
          'Vault balance cannot be negative.',
        );
      }
      totalAllocated += balance;
    }

    final safeToSpend = physicalBalance - totalAllocated;
    final isOverAllocated = safeToSpend < BigInt.zero;
    final deficitAmount = isOverAllocated ? -safeToSpend : BigInt.zero;

    return BalanceSegregationResult(
      physicalBalance: physicalBalance,
      totalAllocated: totalAllocated,
      safeToSpend: safeToSpend,
      isOverAllocated: isOverAllocated,
      deficitAmount: deficitAmount,
    );
  }

  static bool canAllocate({
    required BigInt physicalBalance,
    required Iterable<BigInt> vaultBalances,
    required BigInt allocationAmount,
  }) {
    if (allocationAmount <= BigInt.zero) {
      return false;
    }
    final result = segregate(
      physicalBalance: physicalBalance,
      vaultBalances: vaultBalances,
    );
    return !result.isOverAllocated && allocationAmount <= result.safeToSpend;
  }

  /// Computes goal progress in basis points (0..10000 = 0.00%..100.00%) without floating-point math.
  static int computeProgressBasisPoints({
    required BigInt currentBalance,
    required BigInt? targetAmount,
  }) {
    if (targetAmount == null || targetAmount <= BigInt.zero) {
      return 0;
    }
    if (currentBalance <= BigInt.zero) {
      return 0;
    }
    if (currentBalance >= targetAmount) {
      return FinancialMath.basisPointsScale;
    }

    final scaled =
        (currentBalance * BigInt.from(FinancialMath.basisPointsScale)) ~/
            targetAmount;
    final int bps = scaled.toInt();
    return bps.clamp(0, FinancialMath.basisPointsScale);
  }

  static String formatProgressPercent(int basisPoints) {
    final clamped = basisPoints.clamp(0, FinancialMath.basisPointsScale);
    final whole = clamped ~/ 100;
    final fraction = clamped % 100;
    if (fraction == 0) {
      return '$whole%';
    }
    final tenths = fraction ~/ 10;
    return '$whole.$tenths%';
  }

  static int computeRemainingDays({
    required DateTime targetDate,
    DateTime? referenceDate,
  }) {
    final ref = (referenceDate ?? DateTime.now()).toUtc();
    final refDay = DateTime.utc(ref.year, ref.month, ref.day);
    final targetUtc = targetDate.toUtc();
    final targetDay =
        DateTime.utc(targetUtc.year, targetUtc.month, targetUtc.day);
    final diff = targetDay.difference(refDay).inDays;
    return diff > 0 ? diff : 0;
  }
}
