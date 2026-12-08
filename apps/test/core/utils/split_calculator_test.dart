import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/utils/split_calculator.dart';

void main() {
  group('SplitCalculator', () {
    test('splitEqual divides even amount 50/50 cleanly', () {
      final result = SplitCalculator.splitEqual(
        totalAmount: BigInt.from(150000),
      );

      expect(result.totalAmount, BigInt.from(150000));
      expect(result.personalShare, BigInt.from(75000));
      expect(result.talanganAmount, BigInt.from(75000));
      expect(result.personalShare + result.talanganAmount, result.totalAmount);
      expect(result.participantCount, 2);
    });

    test('splitEqual assigns odd remainder minor unit to personalShare', () {
      final result = SplitCalculator.splitEqual(
        totalAmount: BigInt.from(100001),
      );

      expect(result.personalShare, BigInt.from(50001));
      expect(result.talanganAmount, BigInt.from(50000));
      expect(result.personalShare + result.talanganAmount, result.totalAmount);
    });

    test('splitEqual handles multi-participant splits without precision loss', () {
      final result = SplitCalculator.splitEqual(
        totalAmount: BigInt.from(100),
        participants: 3,
      );

      expect(result.personalShare, BigInt.from(34));
      expect(result.talanganAmount, BigInt.from(66));
      expect(result.personalShare + result.talanganAmount, result.totalAmount);
      expect(result.participantCount, 3);
    });

    test('splitEqual supports BigInt larger than 64-bit signed max', () {
      final huge = BigInt.parse('999999999999999999999');
      final result = SplitCalculator.splitEqual(totalAmount: huge);

      expect(result.personalShare + result.talanganAmount, huge);
      expect(result.personalShare - result.talanganAmount, BigInt.one);
    });

    test('splitCustom calculates talanganAmount deterministically', () {
      final result = SplitCalculator.splitCustom(
        totalAmount: BigInt.from(200000),
        personalShare: BigInt.from(65000),
      );

      expect(result.totalAmount, BigInt.from(200000));
      expect(result.personalShare, BigInt.from(65000));
      expect(result.talanganAmount, BigInt.from(135000));
    });

    test('splitCustom allows 0 personalShare (100% talangan)', () {
      final result = SplitCalculator.splitCustom(
        totalAmount: BigInt.from(120000),
        personalShare: BigInt.zero,
      );

      expect(result.personalShare, BigInt.zero);
      expect(result.talanganAmount, BigInt.from(120000));
    });

    test('throws ArgumentError on invalid totalAmount or share bounds', () {
      expect(
        () => SplitCalculator.splitEqual(totalAmount: BigInt.zero),
        throwsArgumentError,
      );
      expect(
        () => SplitCalculator.splitEqual(
          totalAmount: BigInt.from(1000),
          participants: 1,
        ),
        throwsArgumentError,
      );
      expect(
        () => SplitCalculator.splitCustom(
          totalAmount: BigInt.from(50000),
          personalShare: BigInt.from(-1),
        ),
        throwsArgumentError,
      );
      expect(
        () => SplitCalculator.splitCustom(
          totalAmount: BigInt.from(50000),
          personalShare: BigInt.from(60000),
        ),
        throwsArgumentError,
      );
    });
  });
}
