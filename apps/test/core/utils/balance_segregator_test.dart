import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/utils/balance_segregator.dart';

void main() {
  group('BalanceSegregator Tests (Task #62)', () {
    test('normal positive balance with multiple vaults computes exact Safe-to-Spend', () {
      final result = BalanceSegregator.segregate(
        physicalBalance: BigInt.from(1000000),
        vaultBalances: [BigInt.from(250000), BigInt.from(150000)],
      );

      expect(result.physicalBalance, equals(BigInt.from(1000000)));
      expect(result.totalAllocated, equals(BigInt.from(400000)));
      expect(result.safeToSpend, equals(BigInt.from(600000)));
      expect(result.isOverAllocated, isFalse);
      expect(result.deficitAmount, equals(BigInt.zero));
      expect(result.availableForAllocation, equals(BigInt.from(600000)));
    });

    test('empty vaults leaves full physical balance as Safe-to-Spend', () {
      final result = BalanceSegregator.segregate(
        physicalBalance: BigInt.from(500000),
        vaultBalances: const [],
      );

      expect(result.totalAllocated, equals(BigInt.zero));
      expect(result.safeToSpend, equals(BigInt.from(500000)));
      expect(result.isOverAllocated, isFalse);
    });

    test('zero physical balance with zero vaults yields zero Safe-to-Spend', () {
      final result = BalanceSegregator.segregate(
        physicalBalance: BigInt.zero,
        vaultBalances: const [],
      );

      expect(result.safeToSpend, equals(BigInt.zero));
      expect(result.isOverAllocated, isFalse);
      expect(result.deficitAmount, equals(BigInt.zero));
    });

    test('full allocation leaves zero Safe-to-Spend without deficit flag', () {
      final result = BalanceSegregator.segregate(
        physicalBalance: BigInt.from(750000),
        vaultBalances: [BigInt.from(500000), BigInt.from(250000)],
      );

      expect(result.safeToSpend, equals(BigInt.zero));
      expect(result.isOverAllocated, isFalse);
      expect(result.availableForAllocation, equals(BigInt.zero));
    });

    test('physical balance below total vaults triggers Over-Allocated state', () {
      final result = BalanceSegregator.segregate(
        physicalBalance: BigInt.from(800000),
        vaultBalances: [BigInt.from(600000), BigInt.from(350000)],
      );

      expect(result.totalAllocated, equals(BigInt.from(950000)));
      expect(result.safeToSpend, equals(BigInt.from(-150000)));
      expect(result.isOverAllocated, isTrue);
      expect(result.deficitAmount, equals(BigInt.from(150000)));
      expect(result.availableForAllocation, equals(BigInt.zero));
    });

    test('negative physical balance with zero vaults is flagged Over-Allocated', () {
      final result = BalanceSegregator.segregate(
        physicalBalance: BigInt.from(-50000),
        vaultBalances: const [],
      );

      expect(result.isOverAllocated, isTrue);
      expect(result.deficitAmount, equals(BigInt.from(50000)));
    });

    test('negative vault balance throws ArgumentError', () {
      expect(
        () => BalanceSegregator.segregate(
          physicalBalance: BigInt.from(100000),
          vaultBalances: [BigInt.from(-1)],
        ),
        throwsArgumentError,
      );
    });

    test('handles large 64-bit+ BigInt balances deterministically', () {
      final trillion = BigInt.parse('1000000000000000');
      final part = BigInt.parse('400000000000000');
      final result = BalanceSegregator.segregate(
        physicalBalance: trillion,
        vaultBalances: [part],
      );

      expect(result.safeToSpend, equals(BigInt.parse('600000000000000')));
    });

    test('canAllocate returns true when allocation <= Safe-to-Spend', () {
      expect(
        BalanceSegregator.canAllocate(
          physicalBalance: BigInt.from(1000),
          vaultBalances: [BigInt.from(400)],
          allocationAmount: BigInt.from(600),
        ),
        isTrue,
      );
    });

    test('canAllocate returns false when allocation > Safe-to-Spend', () {
      expect(
        BalanceSegregator.canAllocate(
          physicalBalance: BigInt.from(1000),
          vaultBalances: [BigInt.from(400)],
          allocationAmount: BigInt.from(601),
        ),
        isFalse,
      );
    });

    test('canAllocate returns false for non-positive allocation amount', () {
      expect(
        BalanceSegregator.canAllocate(
          physicalBalance: BigInt.from(1000),
          vaultBalances: const [],
          allocationAmount: BigInt.zero,
        ),
        isFalse,
      );
    });

    test('computeProgressBasisPoints returns 0 for null or zero target', () {
      expect(
        BalanceSegregator.computeProgressBasisPoints(
          currentBalance: BigInt.from(100),
          targetAmount: null,
        ),
        equals(0),
      );
      expect(
        BalanceSegregator.computeProgressBasisPoints(
          currentBalance: BigInt.from(100),
          targetAmount: BigInt.zero,
        ),
        equals(0),
      );
    });

    test('computeProgressBasisPoints computes exact integer basis points', () {
      expect(
        BalanceSegregator.computeProgressBasisPoints(
          currentBalance: BigInt.from(36000000),
          targetAmount: BigInt.from(50000000),
        ),
        equals(7200), // 72.00%
      );
    });

    test('computeProgressBasisPoints clamps at 10000 when current >= target', () {
      expect(
        BalanceSegregator.computeProgressBasisPoints(
          currentBalance: BigInt.from(600),
          targetAmount: BigInt.from(500),
        ),
        equals(10000),
      );
    });

    test('formatProgressPercent formats whole and tenth percentages cleanly', () {
      expect(BalanceSegregator.formatProgressPercent(7200), equals('72%'));
      expect(BalanceSegregator.formatProgressPercent(7250), equals('72.5%'));
      expect(BalanceSegregator.formatProgressPercent(10000), equals('100%'));
    });

    test('computeRemainingDays returns positive days for future date and 0 for past date', () {
      final ref = DateTime.utc(2026, 12, 1, 15, 30);
      expect(
        BalanceSegregator.computeRemainingDays(
          targetDate: DateTime.utc(2026, 12, 11, 2, 0),
          referenceDate: ref,
        ),
        equals(10),
      );
      expect(
        BalanceSegregator.computeRemainingDays(
          targetDate: DateTime.utc(2026, 11, 20),
          referenceDate: ref,
        ),
        equals(0),
      );
    });
  });
}
