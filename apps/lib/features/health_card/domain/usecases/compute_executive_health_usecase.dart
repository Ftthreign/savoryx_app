import 'package:injectable/injectable.dart';
import 'package:savoryx/core/utils/financial_math.dart';
import 'package:savoryx/features/health_card/domain/entities/executive_health_entity.dart';

/// Deterministic zero-floating-point scoring engine producing a 1-page
/// [ExecutiveHealthEntity] from integer [HealthRawInputs].
@lazySingleton
class ComputeExecutiveHealthUseCase {
  const ComputeExecutiveHealthUseCase();

  /// Maximum emergency runway cap tracked in tenths of a month (12.0 months = 120).
  static const int maxRunwayTenthsCap = 120;

  ExecutiveHealthEntity call(HealthRawInputs inputs) {
    final int income =
        inputs.totalIncomeMinorUnits > 0 ? inputs.totalIncomeMinorUnits : 0;
    final int expense =
        inputs.totalExpenseMinorUnits > 0 ? inputs.totalExpenseMinorUnits : 0;
    final int netCashflow = income - expense;

    final int savingsRateBps = income > 0
        ? FinancialMath.multiplyAndDivide(
            netCashflow,
            FinancialMath.basisPointsScale,
            income,
          ).clamp(-FinancialMath.basisPointsScale, FinancialMath.basisPointsScale)
        : (expense > 0 ? -FinancialMath.basisPointsScale : 0);

    final (int needsBps, int wantsBps) = _computeSplitPairBps(
      first: inputs.needsExpenseMinorUnits,
      second: inputs.wantsExpenseMinorUnits,
    );
    final (int fixedBps, int variableBps) = _computeSplitPairBps(
      first: inputs.fixedExpenseMinorUnits,
      second: inputs.variableExpenseMinorUnits,
    );

    final int liquidReserve = inputs.liquidBalanceMinorUnits > 0
        ? inputs.liquidBalanceMinorUnits
        : 0;
    final int essentialBaseline =
        inputs.averageMonthlyEssentialExpenseMinorUnits > 0
            ? inputs.averageMonthlyEssentialExpenseMinorUnits
            : (inputs.needsExpenseMinorUnits > 0
                ? inputs.needsExpenseMinorUnits
                : expense);

    final int emergencyRunwayTenths;
    if (liquidReserve <= 0) {
      emergencyRunwayTenths = 0;
    } else if (essentialBaseline <= 0) {
      emergencyRunwayTenths = 60; // 6.0 bln baseline when cash exists with zero spend.
    } else {
      final int computed = (BigInt.from(liquidReserve) *
              BigInt.from(10) ~/
              BigInt.from(essentialBaseline))
          .toInt();
      emergencyRunwayTenths = computed.clamp(0, maxRunwayTenthsCap);
    }

    final int priorNetWorth = inputs.netWorthPriorQuarterMinorUnits;
    final int netWorthDelta = inputs.netWorthCurrentMinorUnits - priorNetWorth;
    final int netWorthVelocityBps;
    if (priorNetWorth > 0) {
      netWorthVelocityBps = FinancialMath.multiplyAndDivide(
        netWorthDelta,
        FinancialMath.basisPointsScale,
        priorNetWorth,
      ).clamp(-FinancialMath.basisPointsScale, FinancialMath.basisPointsScale * 2);
    } else if (inputs.netWorthCurrentMinorUnits > 0) {
      netWorthVelocityBps = FinancialMath.basisPointsScale;
    } else {
      netWorthVelocityBps = 0;
    }

    // Scoring breakdown (Total 100):
    // 1. Savings Rate (0..35): >= 30% savings -> full 35 points; negative -> 0.
    final int positiveSavingsBps =
        savingsRateBps > 0 ? savingsRateBps : 0;
    final int savingsScore = positiveSavingsBps == 0
        ? 0
        : FinancialMath.multiplyAndDivide(positiveSavingsBps, 35, 3000)
            .clamp(0, 35);

    // 2. Needs vs Wants Balance (0..25): rewards keeping Wants <= 30% (3000 bps).
    final int balanceScore;
    if (expense <= 0) {
      balanceScore = liquidReserve > 0 ? 20 : 12;
    } else if (wantsBps <= 3000) {
      balanceScore = 25;
    } else {
      final int excessWants = wantsBps - 3000;
      final int penalty = FinancialMath.multiplyAndDivide(excessWants, 25, 7000);
      balanceScore = (25 - penalty).clamp(0, 25);
    }

    // 3. Emergency Runway (0..25): >= 6.0 months (60 tenths) -> full 25 points.
    final int runwayScore = emergencyRunwayTenths <= 0
        ? 0
        : FinancialMath.multiplyAndDivide(emergencyRunwayTenths, 25, 60)
            .clamp(0, 25);

    // 4. Net Worth Velocity (0..15): >= +10% (1000 bps) -> full 15 points;
    //    neutral 0% -> 8 points; negative scaled down to 0 at <= -20% (-2000 bps).
    final int velocityScore;
    if (netWorthVelocityBps >= 1000) {
      velocityScore = 15;
    } else if (netWorthVelocityBps >= 0) {
      velocityScore =
          (8 + FinancialMath.multiplyAndDivide(netWorthVelocityBps, 7, 1000))
              .clamp(8, 15);
    } else {
      final int dropAbs = -netWorthVelocityBps;
      final int penalty = FinancialMath.multiplyAndDivide(dropAbs, 8, 2000);
      velocityScore = (8 - penalty).clamp(0, 8);
    }

    final bool hasZeroFinancialData = inputs.transactionCount == 0 &&
        liquidReserve == 0 &&
        income == 0 &&
        expense == 0;

    final int overallScore = hasZeroFinancialData
        ? 0
        : (savingsScore + balanceScore + runwayScore + velocityScore)
            .clamp(0, 100);
    final HealthGrade grade = HealthGrade.fromScore(overallScore);

    return ExecutiveHealthEntity(
      periodLabel: inputs.periodLabel,
      overallScore: overallScore,
      grade: grade,
      savingsRateBasisPoints: savingsRateBps,
      needsBasisPoints: needsBps,
      wantsBasisPoints: wantsBps,
      fixedExpenseBasisPoints: fixedBps,
      variableExpenseBasisPoints: variableBps,
      emergencyRunwayTenths: emergencyRunwayTenths,
      netWorthVelocityBasisPoints: netWorthVelocityBps,
      totalIncomeMinorUnits: income,
      totalExpenseMinorUnits: expense,
      netCashflowMinorUnits: netCashflow,
      liquidReserveMinorUnits: liquidReserve,
      currentNetWorthMinorUnits: inputs.netWorthCurrentMinorUnits,
      savingsScore: hasZeroFinancialData ? 0 : savingsScore,
      balanceScore: hasZeroFinancialData ? 0 : balanceScore,
      runwayScore: hasZeroFinancialData ? 0 : runwayScore,
      velocityScore: hasZeroFinancialData ? 0 : velocityScore,
      summaryMessage: _buildSummaryMessage(
        hasZeroFinancialData: hasZeroFinancialData,
        grade: grade,
        savingsRateBps: savingsRateBps,
        runwayTenths: emergencyRunwayTenths,
      ),
      currency: inputs.currency,
      transactionCount: inputs.transactionCount,
    );
  }

  static (int, int) _computeSplitPairBps({
    required int first,
    required int second,
  }) {
    final int safeFirst = first > 0 ? first : 0;
    final int safeSecond = second > 0 ? second : 0;
    final int total = safeFirst + safeSecond;
    if (total <= 0) {
      return (0, 0);
    }
    final int firstBps = FinancialMath.multiplyAndDivide(
      safeFirst,
      FinancialMath.basisPointsScale,
      total,
    ).clamp(0, FinancialMath.basisPointsScale);
    return (firstBps, FinancialMath.basisPointsScale - firstBps);
  }

  static String _buildSummaryMessage({
    required bool hasZeroFinancialData,
    required HealthGrade grade,
    required int savingsRateBps,
    required int runwayTenths,
  }) {
    if (hasZeroFinancialData) {
      return 'Catat transaksi atau atur saldo akun untuk mulai menghitung skor kesehatan finansial bulanan.';
    }
    final int wholeRunway = runwayTenths ~/ 10;
    final int tenthsRunway = runwayTenths % 10;
    final String runwayText = '$wholeRunway.$tenthsRunway bulan';
    if (savingsRateBps < 0) {
      return 'Pengeluaran bulan ini melebihi pemasukan. Cadangan likuid cukup untuk $runwayText; prioritaskan pemangkasan Wants.';
    }
    return switch (grade) {
      HealthGrade.a =>
        'Arus kas surplus dan terkendali. Cadangan likuid aman menopang biaya pokok selama $runwayText.',
      HealthGrade.b =>
        'Momentum tabungan positif dengan runway darurat $runwayText. Jaga rasio Wants tetap di bawah 30%.',
      HealthGrade.c =>
        'Keseimbangan arus kas perlu diawasi dengan buffer darurat $runwayText. Tambah alokasi Sinking Fund.',
      HealthGrade.d =>
        'Tekanan arus kas terdeteksi (runway $runwayText). Fokuskan pengeluaran hanya pada kebutuhan pokok.',
    };
  }
}
