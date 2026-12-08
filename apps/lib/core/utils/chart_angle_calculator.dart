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
}
