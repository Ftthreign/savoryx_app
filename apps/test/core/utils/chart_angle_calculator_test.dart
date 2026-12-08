import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/utils/chart_angle_calculator.dart';
import 'package:savoryx/core/utils/financial_math.dart';

void main() {
  group('ChartAngleCalculator', () {
    test('allocates exact 36000 millidegrees and 10000 bps across equal thirds', () {
      final List<ChartAngleSegment> segments =
          ChartAngleCalculator.computeSegments(<int>[100, 100, 100]);

      expect(segments, hasLength(3));
      final int sweepSum = segments.fold<int>(
        0,
        (int sum, ChartAngleSegment s) => sum + s.sweepMillidegrees,
      );
      final int bpsSum = segments.fold<int>(
        0,
        (int sum, ChartAngleSegment s) => sum + s.basisPoints,
      );

      expect(sweepSum, ChartAngleCalculator.fullCircleMillidegrees);
      expect(bpsSum, FinancialMath.basisPointsScale);
      expect(segments[0].startMillidegrees, ChartAngleCalculator.topStartMillidegrees);
      expect(
        segments[1].startMillidegrees,
        segments[0].startMillidegrees + segments[0].sweepMillidegrees,
      );
    });

    test('handles skewed proportions cleanly without overflow', () {
      final List<ChartAngleSegment> segments = ChartAngleCalculator.computeSegments(
        <int>[1000000000, 333333333, 666666667],
      );

      final int sweepSum = segments.fold<int>(
        0,
        (int sum, ChartAngleSegment s) => sum + s.sweepMillidegrees,
      );
      expect(sweepSum, 36000);
      expect(segments[0].basisPoints, 5000);
    });

    test('returns empty list for empty or all-zero input', () {
      expect(ChartAngleCalculator.computeSegments(<int>[]), isEmpty);
      expect(ChartAngleCalculator.computeSegments(<int>[0, 0, 0]), isEmpty);
    });

    test('throws ArgumentError on negative segment amount', () {
      expect(
        () => ChartAngleCalculator.computeSegments(<int>[500, -100]),
        throwsArgumentError,
      );
    });

    test('normalizeMillidegrees wraps negative and overflowing values to [0, 36000)', () {
      expect(ChartAngleCalculator.normalizeMillidegrees(-9000), 27000);
      expect(ChartAngleCalculator.normalizeMillidegrees(45000), 9000);
      expect(ChartAngleCalculator.normalizeMillidegrees(36000), 0);
    });
  });
}
