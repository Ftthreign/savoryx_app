import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:savoryx/core/utils/financial_math.dart';

/// Immutable geometric slice derived purely from integer minor-unit amounts.
class ChartAngleSegment extends Equatable {
  const ChartAngleSegment({
    required this.index,
    required this.amountMinorUnits,
    required this.startMillidegrees,
    required this.sweepMillidegrees,
    required this.basisPoints,
  });

  final int index;
  final int amountMinorUnits;
  final int startMillidegrees;
  final int sweepMillidegrees;
  final int basisPoints;

  /// Converts [millidegrees] (36,000 = full circle) to radians only at draw time.
  static double toRadians(int millidegrees) => millidegrees * math.pi / 18000.0;

  double get startRadians => toRadians(startMillidegrees);
  double get sweepRadians => toRadians(sweepMillidegrees);

  @override
  List<Object?> get props => <Object?>[
        index,
        amountMinorUnits,
        startMillidegrees,
        sweepMillidegrees,
        basisPoints,
      ];
}

/// Deterministic integer angle calculator operating in 1/100th-degree millidegrees.
abstract final class ChartAngleCalculator {
  /// Full circle represented as 36,000 millidegrees (360.00 degrees).
  static const int fullCircleMillidegrees = 36000;

  /// Top 12 o'clock starting offset (-90.00 degrees).
  static const int topStartMillidegrees = -9000;

  /// Horseshoe 240-degree radial gauge starting angle (150.00 deg = ~8 o'clock).
  static const int gaugeStartMillidegrees = 15000;

  /// Horseshoe 240-degree total sweep (240.00 deg = 24,000 millidegrees).
  static const int gaugeSweepMillidegrees = 24000;

  /// Computes contiguous arc slices whose sweep angles sum strictly to 36,000 millidegrees
  /// and whose basis points sum strictly to 10,000 bps via Hare-Niemeyer allocation.
  static List<ChartAngleSegment> computeSegments(
    List<int> amountsMinorUnits, {
    int startOffsetMillidegrees = topStartMillidegrees,
  }) {
    if (amountsMinorUnits.isEmpty) {
      return const <ChartAngleSegment>[];
    }

    int total = 0;
    for (final int amount in amountsMinorUnits) {
      if (amount < 0) {
        throw ArgumentError.value(
          amount,
          'amountsMinorUnits',
          'Chart segment amounts cannot be negative.',
        );
      }
      total += amount;
    }

    if (total == 0) {
      return const <ChartAngleSegment>[];
    }

    final List<int> sweeps =
        FinancialMath.allocate(fullCircleMillidegrees, amountsMinorUnits);
    final List<int> bpsList =
        FinancialMath.allocate(FinancialMath.basisPointsScale, amountsMinorUnits);

    final List<ChartAngleSegment> segments = <ChartAngleSegment>[];
    int cursor = startOffsetMillidegrees;

    for (int i = 0; i < amountsMinorUnits.length; i++) {
      final int sweep = sweeps[i];
      segments.add(
        ChartAngleSegment(
          index: i,
          amountMinorUnits: amountsMinorUnits[i],
          startMillidegrees: cursor,
          sweepMillidegrees: sweep,
          basisPoints: bpsList[i],
        ),
      );
      cursor += sweep;
    }

    return List<ChartAngleSegment>.unmodifiable(segments);
  }

  /// Normalizes any angle in millidegrees into [0, 36000).
  static int normalizeMillidegrees(int millidegrees) {
    final int mod = millidegrees % fullCircleMillidegrees;
    return mod < 0 ? mod + fullCircleMillidegrees : mod;
  }

  /// Resolves which [ChartAngleSegment] contains Cartesian offset ([dx], [dy])
  /// relative to the donut center, returning null if outside `[innerRadius, outerRadius]`.
  static int? hitTestPolar({
    required double dx,
    required double dy,
    required double innerRadius,
    required double outerRadius,
    required List<ChartAngleSegment> segments,
  }) {
    if (segments.isEmpty || outerRadius <= innerRadius) {
      return null;
    }

    final double distance = math.sqrt((dx * dx) + (dy * dy));
    if (distance < innerRadius || distance > outerRadius) {
      return null;
    }

    final double radians = math.atan2(dy, dx);
    final int touchedMillidegrees =
        normalizeMillidegrees((radians * 18000.0 / math.pi).round());

    for (final ChartAngleSegment seg in segments) {
      if (seg.sweepMillidegrees <= 0) {
        continue;
      }
      if (seg.sweepMillidegrees >= fullCircleMillidegrees) {
        return seg.index;
      }

      final int startNorm = normalizeMillidegrees(seg.startMillidegrees);
      final int endNorm = startNorm + seg.sweepMillidegrees;

      if (touchedMillidegrees >= startNorm && touchedMillidegrees < endNorm) {
        return seg.index;
      }
      if (endNorm > fullCircleMillidegrees &&
          (touchedMillidegrees + fullCircleMillidegrees) < endNorm) {
        return seg.index;
      }
    }

    return null;
  }

  /// Formats integer basis points (0..10000) into single-decimal percent label (e.g. 6050 -> "60.5%").
  static String formatBasisPointsPercentage(int basisPoints) {
    final int clamped =
        basisPoints.clamp(0, FinancialMath.basisPointsScale);
    final int tenths = clamped ~/ 10;
    final int whole = tenths ~/ 10;
    final int frac = tenths % 10;
    return '$whole.$frac%';
  }

  /// Maps clamped velocity [basisPoints] (0..10000) to needle angle in millidegrees
  /// across the 240-degree gauge arc (`15000` at 0% -> `27000` top at 50% -> `39000` at 100%).
  static int gaugeNeedleMillidegrees(int basisPoints) {
    final int clamped =
        basisPoints.clamp(0, FinancialMath.basisPointsScale);
    final int delta = FinancialMath.multiplyAndDivide(
      clamped,
      gaugeSweepMillidegrees,
      FinancialMath.basisPointsScale,
    );
    return gaugeStartMillidegrees + delta;
  }

  /// Computes deterministic velocity basis points (0..10000) from integer minor units.
  static int velocityBasisPointsFromAmounts({
    required int spentMinorUnits,
    required int limitMinorUnits,
  }) {
    if (spentMinorUnits <= 0) {
      return 0;
    }
    if (limitMinorUnits <= 0) {
      return FinancialMath.basisPointsScale;
    }
    return FinancialMath.multiplyAndDivide(
      spentMinorUnits,
      FinancialMath.basisPointsScale,
      limitMinorUnits,
    ).clamp(0, FinancialMath.basisPointsScale);
  }
}
