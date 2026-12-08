import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/utils/rollover_engine.dart';

void main() {
  group('BudgetRolloverEngine Tests', () {
    test('carries forward pure surplus into effectiveBudget', () {
      final result = BudgetRolloverEngine.computeRollover(
        baseAllocated: BigInt.from(3000000),
        priorAllocated: BigInt.from(3000000),
        priorSpent: BigInt.from(2400000),
      );

      expect(result.rawVariance, BigInt.from(600000));
      expect(result.appliedRollover, BigInt.from(600000));
      expect(result.effectiveBudget, BigInt.from(3600000));
      expect(result.isDeficitOverflow, isFalse);
    });

    test('zero variance produces zero rollover and keeps baseAllocated', () {
      final result = BudgetRolloverEngine.computeRollover(
        baseAllocated: BigInt.from(2500000),
        priorAllocated: BigInt.from(2500000),
        priorSpent: BigInt.from(2500000),
      );

      expect(result.rawVariance, BigInt.zero);
      expect(result.appliedRollover, BigInt.zero);
      expect(result.effectiveBudget, BigInt.from(2500000));
      expect(result.isDeficitOverflow, isFalse);
    });

    test('carries forward pure deficit reducing effectiveBudget', () {
      final result = BudgetRolloverEngine.computeRollover(
        baseAllocated: BigInt.from(3000000),
        priorAllocated: BigInt.from(3000000),
        priorSpent: BigInt.from(3500000),
      );

      expect(result.rawVariance, BigInt.from(-500000));
      expect(result.appliedRollover, BigInt.from(-500000));
      expect(result.effectiveBudget, BigInt.from(2500000));
      expect(result.isDeficitOverflow, isFalse);
    });

    test('clamps effectiveBudget to zero and flags isDeficitOverflow when deficit exceeds base', () {
      final result = BudgetRolloverEngine.computeRollover(
        baseAllocated: BigInt.from(1000000),
        priorAllocated: BigInt.from(1000000),
        priorSpent: BigInt.from(2500000),
      );

      expect(result.rawVariance, BigInt.from(-1500000));
      expect(result.appliedRollover, BigInt.from(-1500000));
      expect(result.effectiveBudget, BigInt.zero);
      expect(result.isDeficitOverflow, isTrue);
    });

    test('applies maxSurplusCarryForward cap when surplus exceeds limit', () {
      final result = BudgetRolloverEngine.computeRollover(
        baseAllocated: BigInt.from(3000000),
        priorAllocated: BigInt.from(3000000),
        priorSpent: BigInt.from(1500000),
        maxSurplusCarryForward: BigInt.from(500000),
      );

      expect(result.rawVariance, BigInt.from(1500000));
      expect(result.appliedRollover, BigInt.from(500000));
      expect(result.effectiveBudget, BigInt.from(3500000));
    });

    test('keeps full surplus when below maxSurplusCarryForward cap', () {
      final result = BudgetRolloverEngine.computeRollover(
        baseAllocated: BigInt.from(3000000),
        priorAllocated: BigInt.from(3000000),
        priorSpent: BigInt.from(2700000),
        maxSurplusCarryForward: BigInt.from(500000),
      );

      expect(result.appliedRollover, BigInt.from(300000));
      expect(result.effectiveBudget, BigInt.from(3300000));
    });

    test('does not cap deficit when maxSurplusCarryForward is set', () {
      final result = BudgetRolloverEngine.computeRollover(
        baseAllocated: BigInt.from(3000000),
        priorAllocated: BigInt.from(3000000),
        priorSpent: BigInt.from(3800000),
        maxSurplusCarryForward: BigInt.from(500000),
      );

      expect(result.appliedRollover, BigInt.from(-800000));
      expect(result.effectiveBudget, BigInt.from(2200000));
    });

    test('handles zero baseAllocated and zero prior budget cleanly', () {
      final result = BudgetRolloverEngine.computeRollover(
        baseAllocated: BigInt.zero,
        priorAllocated: BigInt.zero,
        priorSpent: BigInt.zero,
      );

      expect(result.effectiveBudget, BigInt.zero);
      expect(result.isDeficitOverflow, isFalse);
    });

    test('throws ArgumentError for negative rollover parameters', () {
      expect(
        () => BudgetRolloverEngine.computeRollover(
          baseAllocated: BigInt.from(-1),
          priorAllocated: BigInt.zero,
          priorSpent: BigInt.zero,
        ),
        throwsArgumentError,
      );
      expect(
        () => BudgetRolloverEngine.computeRollover(
          baseAllocated: BigInt.zero,
          priorAllocated: BigInt.from(-1),
          priorSpent: BigInt.zero,
        ),
        throwsArgumentError,
      );
      expect(
        () => BudgetRolloverEngine.computeRollover(
          baseAllocated: BigInt.zero,
          priorAllocated: BigInt.zero,
          priorSpent: BigInt.from(-1),
        ),
        throwsArgumentError,
      );
      expect(
        () => BudgetRolloverEngine.computeRollover(
          baseAllocated: BigInt.zero,
          priorAllocated: BigInt.zero,
          priorSpent: BigInt.zero,
          maxSurplusCarryForward: BigInt.from(-10),
        ),
        throwsArgumentError,
      );
    });

    test('computes dailySafeToSpend deterministically without floating-point drift', () {
      // 30-day month, 21 days left -> elapsed = 10 days.
      // Effective 3,000,000, spent 800,000 -> remaining 2,200,000 ~/ 21 = 104,761
      final runway = BudgetRolloverEngine.computeDailySafeToSpend(
        effectiveBudget: BigInt.from(3000000),
        currentSpent: BigInt.from(800000),
        remainingDaysInMonth: 21,
        totalDaysInMonth: 30,
      );

      expect(runway.remainingBudget, BigInt.from(2200000));
      expect(runway.dailySafeToSpend, BigInt.from(104761));
      expect(runway.elapsedDaysInMonth, 10);
      expect(runway.spendingPaceBasisPoints, 8000); // 80.00% of prorated 1,000,000
      expect(runway.paceStatus, SpendingPaceStatus.onTrack);
    });

    test('handles exact end-of-month period where remainingDaysInMonth == 1', () {
      final remainingDays = BudgetRolloverEngine.computeRemainingDaysInMonth(
        DateTime.utc(2026, 12, 31),
      );
      expect(remainingDays, 1);

      final runway = BudgetRolloverEngine.computeDailySafeToSpend(
        effectiveBudget: BigInt.from(3100000),
        currentSpent: BigInt.from(2500000),
        remainingDaysInMonth: remainingDays,
        totalDaysInMonth: 31,
      );

      expect(runway.remainingBudget, BigInt.from(600000));
      expect(runway.dailySafeToSpend, BigInt.from(600000));
      expect(runway.paceStatus, SpendingPaceStatus.onTrack);
    });

    test('classifies caution pace between 85% and 100% inclusive', () {
      // Day 10 of 30 (prorated 1,000,000): spent 900,000 -> 9000 bps -> caution
      final caution = BudgetRolloverEngine.computeDailySafeToSpend(
        effectiveBudget: BigInt.from(3000000),
        currentSpent: BigInt.from(900000),
        remainingDaysInMonth: 21,
        totalDaysInMonth: 30,
      );
      expect(caution.spendingPaceBasisPoints, 9000);
      expect(caution.paceStatus, SpendingPaceStatus.caution);

      // Exact 100% boundary (10000 bps) remains caution while within total budget
      final boundary = BudgetRolloverEngine.computeDailySafeToSpend(
        effectiveBudget: BigInt.from(3000000),
        currentSpent: BigInt.from(1000000),
        remainingDaysInMonth: 21,
        totalDaysInMonth: 30,
      );
      expect(boundary.spendingPaceBasisPoints, 10000);
      expect(boundary.paceStatus, SpendingPaceStatus.caution);
    });

    test('classifies overspending pace when > 100% even with positive remaining budget', () {
      // Day 10 of 30 (prorated 1,000,000): spent 1,250,000 -> 12500 bps -> overspending
      final runway = BudgetRolloverEngine.computeDailySafeToSpend(
        effectiveBudget: BigInt.from(3000000),
        currentSpent: BigInt.from(1250000),
        remainingDaysInMonth: 21,
        totalDaysInMonth: 30,
      );

      expect(runway.remainingBudget, BigInt.from(1750000));
      expect(runway.spendingPaceBasisPoints, 12500);
      expect(runway.paceStatus, SpendingPaceStatus.overspending);
    });

    test('returns zero dailySafeToSpend and overspending when over total budget', () {
      final runway = BudgetRolloverEngine.computeDailySafeToSpend(
        effectiveBudget: BigInt.from(2000000),
        currentSpent: BigInt.from(2400000),
        remainingDaysInMonth: 10,
        totalDaysInMonth: 30,
      );

      expect(runway.remainingBudget, BigInt.from(-400000));
      expect(runway.dailySafeToSpend, BigInt.zero);
      expect(runway.paceStatus, SpendingPaceStatus.overspending);
    });

    test('computeRemainingDaysInMonth handles leap years and varied month lengths', () {
      // 2024 is leap year (Feb has 29 days)
      expect(
        BudgetRolloverEngine.computeRemainingDaysInMonth(
          DateTime.utc(2024, 2, 28),
        ),
        2,
      );
      expect(
        BudgetRolloverEngine.computeRemainingDaysInMonth(
          DateTime.utc(2024, 2, 29),
        ),
        1,
      );
      // 2026 is non-leap year (Feb has 28 days)
      expect(
        BudgetRolloverEngine.computeRemainingDaysInMonth(
          DateTime.utc(2026, 2, 28),
        ),
        1,
      );
      // April has 30 days
      expect(
        BudgetRolloverEngine.computeRemainingDaysInMonth(
          DateTime.utc(2026, 4, 15),
        ),
        16,
      );
    });

    test('supports arbitrarily large BigInt amounts beyond 64-bit integer range', () {
      final hugeBase = BigInt.parse('1000000000000000000000');
      final hugePrior = BigInt.parse('500000000000000000000');
      final hugeSpent = BigInt.parse('200000000000000000000');

      final rollover = BudgetRolloverEngine.computeRollover(
        baseAllocated: hugeBase,
        priorAllocated: hugePrior,
        priorSpent: hugeSpent,
      );
      expect(
        rollover.effectiveBudget,
        BigInt.parse('1300000000000000000000'),
      );

      final runway = BudgetRolloverEngine.computeDailySafeToSpend(
        effectiveBudget: rollover.effectiveBudget,
        currentSpent: BigInt.parse('300000000000000000000'),
        remainingDaysInMonth: 10,
        totalDaysInMonth: 30,
      );
      expect(
        runway.dailySafeToSpend,
        BigInt.parse('100000000000000000000'),
      );
      expect(runway.paceStatus, SpendingPaceStatus.onTrack);
    });
  });
}
