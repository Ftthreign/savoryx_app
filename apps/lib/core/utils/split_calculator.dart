import 'package:savoryx/core/utils/financial_math.dart';

/// Immutable result of splitting a bill deterministically using pure integer math.
class SplitBillResult {
  const SplitBillResult({
    required this.totalAmount,
    required this.personalShare,
    required this.talanganAmount,
    required this.participantCount,
  });

  /// Total physical bill paid up-front from the payer's account (minor units).
  final BigInt totalAmount;

  /// Portion consumed by the user (logged as personal EXPENSE, minor units).
  final BigInt personalShare;

  /// Portion fronted for friend(s) (logged as LENT receivable, minor units).
  final BigInt talanganAmount;

  /// Total people sharing the bill (>= 2).
  final int participantCount;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SplitBillResult &&
        other.totalAmount == totalAmount &&
        other.personalShare == personalShare &&
        other.talanganAmount == talanganAmount &&
        other.participantCount == participantCount;
  }

  @override
  int get hashCode =>
      Object.hash(totalAmount, personalShare, talanganAmount, participantCount);
}

/// Deterministic, zero-floating-point bill splitting utilities for Talangan flows.
abstract final class SplitCalculator {
  /// Splits [totalAmount] between the user ([personalShare]) and a friend's
  /// fronted receivable (`totalAmount - personalShare`).
  static SplitBillResult splitCustom({
    required BigInt totalAmount,
    required BigInt personalShare,
  }) {
    if (totalAmount <= BigInt.zero) {
      throw ArgumentError.value(
        totalAmount,
        'totalAmount',
        'Total amount must be greater than zero.',
      );
    }
    if (personalShare < BigInt.zero || personalShare > totalAmount) {
      throw ArgumentError.value(
        personalShare,
        'personalShare',
        'Personal share must be between 0 and totalAmount.',
      );
    }

    final talanganAmount = totalAmount - personalShare;
    return SplitBillResult(
      totalAmount: totalAmount,
      personalShare: personalShare,
      talanganAmount: talanganAmount,
      participantCount: 2,
    );
  }

  /// Splits [totalAmount] equally across [participants] using deterministic
  /// largest-remainder integer division (`BigInt`).
  ///
  /// Any odd remainder minor unit is assigned to the payer's [personalShare]
  /// so `personalShare + talanganAmount == totalAmount` always holds strictly.
  static SplitBillResult splitEqual({
    required BigInt totalAmount,
    int participants = 2,
  }) {
    if (totalAmount <= BigInt.zero) {
      throw ArgumentError.value(
        totalAmount,
        'totalAmount',
        'Total amount must be greater than zero.',
      );
    }
    if (participants < 2) {
      throw ArgumentError.value(
        participants,
        'participants',
        'Participants must be at least 2.',
      );
    }

    final BigInt personalShare;
    if (totalAmount.isValidInt) {
      final parts = FinancialMath.allocate(
        totalAmount.toInt(),
        List<int>.filled(participants, 1),
      );
      personalShare = BigInt.from(parts.first);
    } else {
      final divisor = BigInt.from(participants);
      final base = totalAmount ~/ divisor;
      final remainder = totalAmount % divisor;
      personalShare = remainder > BigInt.zero ? base + BigInt.one : base;
    }

    return SplitBillResult(
      totalAmount: totalAmount,
      personalShare: personalShare,
      talanganAmount: totalAmount - personalShare,
      participantCount: participants,
    );
  }
}
