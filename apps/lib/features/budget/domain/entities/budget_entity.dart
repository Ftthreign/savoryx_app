import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:savoryx/core/utils/rollover_engine.dart';

part 'budget_entity.freezed.dart';

/// Immutable domain entity representing a monthly category rolling budget.
@freezed
class BudgetEntity with _$BudgetEntity {
  const BudgetEntity._();

  const factory BudgetEntity({
    required String id,
    required String categoryId,
    required String period,
    required BigInt allocatedAmount,
    required BigInt spentAmount,
    required BigInt rolloverAmount,
    @Default(true) bool isActive,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? deletedAt,
    @Default(false) bool isSynced,
  }) = _BudgetEntity;

  bool get isDeleted => deletedAt != null;

  /// Effective spending cap (`max(0, allocatedAmount + rolloverAmount)`).
  BigInt get effectiveAllocated {
    final sum = allocatedAmount + rolloverAmount;
    return sum < BigInt.zero ? BigInt.zero : sum;
  }

  BigInt get remainingAmount => effectiveAllocated - spentAmount;
}

/// Output summary produced after rolling prior-period variances into a period.
@freezed
class RolloverResultEntity with _$RolloverResultEntity {
  const factory RolloverResultEntity({
    required String targetPeriod,
    required String priorPeriod,
    required List<BudgetEntity> updatedBudgets,
    required BigInt totalRolloverApplied,
  }) = _RolloverResultEntity;
}

/// Aggregated monthly runway state backing [DailySafeToSpendCard] and [BudgetBloc].
@freezed
class DailyRunwayEntity with _$DailyRunwayEntity {
  const factory DailyRunwayEntity({
    required String period,
    required List<BudgetEntity> budgets,
    required BigInt totalEffectiveBudget,
    required BigInt totalSpent,
    required BigInt totalRolloverApplied,
    required DailyRunwayResult runway,
  }) = _DailyRunwayEntity;
}
