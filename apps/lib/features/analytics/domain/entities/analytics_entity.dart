import 'package:freezed_annotation/freezed_annotation.dart';

part 'analytics_entity.freezed.dart';

/// Filter window supported by the offline analytics dashboard.
enum AnalyticsPeriod {
  currentMonth,
  last30Days,
  allTime;

  String get label => switch (this) {
        AnalyticsPeriod.currentMonth => 'Bulan Ini',
        AnalyticsPeriod.last30Days => '30 Hari',
        AnalyticsPeriod.allTime => 'Semua',
      };
}

/// Aggregated category spending slice computed deterministically in integer minor units.
@freezed
class AnalyticsCategorySliceEntity with _$AnalyticsCategorySliceEntity {
  const factory AnalyticsCategorySliceEntity({
    required String categoryId,
    required String categoryName,
    required String colorHex,
    required int amountMinorUnits,
    required int transactionCount,
  }) = _AnalyticsCategorySliceEntity;
}

/// Deterministic financial burn velocity and savings ratio metrics in integer basis points.
@freezed
class FinancialVelocityEntity with _$FinancialVelocityEntity {
  const factory FinancialVelocityEntity({
    required int totalExpenseMinorUnits,
    required int totalIncomeMinorUnits,
    required int totalBudgetMinorUnits,
    required int velocityBasisPoints,
    required int savingsRateBasisPoints,
    @Default(false) bool hasBudgetBaseline,
  }) = _FinancialVelocityEntity;
}

/// Complete snapshot returned by [AnalyticsRepository] for a selected [AnalyticsPeriod].
@freezed
class AnalyticsSummaryEntity with _$AnalyticsSummaryEntity {
  const factory AnalyticsSummaryEntity({
    required AnalyticsPeriod period,
    required List<AnalyticsCategorySliceEntity> slices,
    required FinancialVelocityEntity velocity,
    required int totalExpenseMinorUnits,
  }) = _AnalyticsSummaryEntity;
}
