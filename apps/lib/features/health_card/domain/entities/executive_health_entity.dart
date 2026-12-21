import 'package:freezed_annotation/freezed_annotation.dart';

part 'executive_health_entity.freezed.dart';

/// Objective financial health grading tiers derived from the 0..100 composite score.
enum HealthGrade {
  a,
  b,
  c,
  d;

  String get letter => switch (this) {
        HealthGrade.a => 'A',
        HealthGrade.b => 'B',
        HealthGrade.c => 'C',
        HealthGrade.d => 'D',
      };

  String get title => switch (this) {
        HealthGrade.a => 'Optimal Financial Runway',
        HealthGrade.b => 'Solid Financial Momentum',
        HealthGrade.c => 'Watch Cashflow Balance',
        HealthGrade.d => 'Recovery Action Needed',
      };

  static HealthGrade fromScore(int score) {
    if (score >= 85) {
      return HealthGrade.a;
    }
    if (score >= 70) {
      return HealthGrade.b;
    }
    if (score >= 50) {
      return HealthGrade.c;
    }
    return HealthGrade.d;
  }
}

/// Deterministic integer inputs collected offline for monthly health evaluation.
@freezed
class HealthRawInputs with _$HealthRawInputs {
  const factory HealthRawInputs({
    required String periodLabel,
    required int totalIncomeMinorUnits,
    required int totalExpenseMinorUnits,
    required int needsExpenseMinorUnits,
    required int wantsExpenseMinorUnits,
    required int fixedExpenseMinorUnits,
    required int variableExpenseMinorUnits,
    required int liquidBalanceMinorUnits,
    required int totalVaultBalanceMinorUnits,
    required int netWorthCurrentMinorUnits,
    required int netWorthPriorQuarterMinorUnits,
    required int averageMonthlyEssentialExpenseMinorUnits,
    @Default('IDR') String currency,
    @Default(0) int transactionCount,
  }) = _HealthRawInputs;
}

/// Complete 1-page Executive Financial Health report entity with pure integer metrics.
@freezed
class ExecutiveHealthEntity with _$ExecutiveHealthEntity {
  const ExecutiveHealthEntity._();

  const factory ExecutiveHealthEntity({
    required String periodLabel,
    required int overallScore,
    required HealthGrade grade,
    required int savingsRateBasisPoints,
    required int needsBasisPoints,
    required int wantsBasisPoints,
    required int fixedExpenseBasisPoints,
    required int variableExpenseBasisPoints,
    required int emergencyRunwayTenths,
    required int netWorthVelocityBasisPoints,
    required int totalIncomeMinorUnits,
    required int totalExpenseMinorUnits,
    required int netCashflowMinorUnits,
    required int liquidReserveMinorUnits,
    required int currentNetWorthMinorUnits,
    required int savingsScore,
    required int balanceScore,
    required int runwayScore,
    required int velocityScore,
    required String summaryMessage,
    @Default('IDR') String currency,
    @Default(0) int transactionCount,
  }) = _ExecutiveHealthEntity;

  /// Formats `emergencyRunwayTenths` (e.g., 42 -> "4.2 bln") without floats.
  String get formattedRunwayMonths {
    final int whole = emergencyRunwayTenths ~/ 10;
    final int tenths = (emergencyRunwayTenths % 10).abs();
    return '$whole.$tenths bln';
  }
}
