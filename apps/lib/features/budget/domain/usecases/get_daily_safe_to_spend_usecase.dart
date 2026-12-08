import 'package:injectable/injectable.dart';
import 'package:savoryx/core/utils/rollover_engine.dart';
import 'package:savoryx/features/budget/domain/entities/budget_entity.dart';
import 'package:savoryx/features/budget/domain/repositories/budget_repository.dart';

/// Single-responsibility use case aggregating active category budgets for a period
/// into a deterministic [DailyRunwayEntity].
@lazySingleton
class GetDailySafeToSpendUseCase {
  const GetDailySafeToSpendUseCase(this._repository);

  final BudgetRepository _repository;

  Future<DailyRunwayEntity> call({
    required String period,
    List<BudgetEntity>? budgets,
    DateTime? referenceDate,
  }) async {
    final List<BudgetEntity> activeBudgets = (budgets ??
            await _repository.getBudgetsByPeriod(period))
        .where((b) => b.isActive && !b.isDeleted)
        .toList(growable: false);

    final BigInt totalEffective = activeBudgets.fold<BigInt>(
      BigInt.zero,
      (acc, b) => acc + b.effectiveAllocated,
    );
    final BigInt totalSpent = activeBudgets.fold<BigInt>(
      BigInt.zero,
      (acc, b) => acc + b.spentAmount,
    );
    final BigInt totalRollover = activeBudgets.fold<BigInt>(
      BigInt.zero,
      (acc, b) => acc + b.rolloverAmount,
    );

    final DateTime ref = referenceDate ?? DateTime.now().toUtc();
    final int remainingDays =
        BudgetRolloverEngine.computeRemainingDaysInMonth(ref);
    final int totalDays = BudgetRolloverEngine.computeTotalDaysInMonth(ref);

    final runway = BudgetRolloverEngine.computeDailySafeToSpend(
      effectiveBudget: totalEffective,
      currentSpent: totalSpent,
      remainingDaysInMonth: remainingDays,
      totalDaysInMonth: totalDays,
    );

    return DailyRunwayEntity(
      period: period,
      budgets: activeBudgets,
      totalEffectiveBudget: totalEffective,
      totalSpent: totalSpent,
      totalRolloverApplied: totalRollover,
      runway: runway,
    );
  }
}
