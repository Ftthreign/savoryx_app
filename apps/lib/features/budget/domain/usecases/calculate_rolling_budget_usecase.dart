import 'package:injectable/injectable.dart';
import 'package:savoryx/core/utils/rollover_engine.dart';
import 'package:savoryx/features/budget/domain/entities/budget_entity.dart';
import 'package:savoryx/features/budget/domain/repositories/budget_repository.dart';

/// Single-responsibility use case that computes prior-period budget variance
/// (surplus/deficit) via [BudgetRolloverEngine] and persists rollover amounts
/// onto [targetPeriod] category budgets.
@lazySingleton
class CalculateRollingBudgetUseCase {
  const CalculateRollingBudgetUseCase(this._repository);

  final BudgetRepository _repository;

  static final RegExp _periodPattern = RegExp(r'^\d{4}-(0[1-9]|1[0-2])$');

  Future<RolloverResultEntity> call({
    required String targetPeriod,
    String? priorPeriod,
    BigInt? maxSurplusCarryForward,
  }) async {
    if (!_periodPattern.hasMatch(targetPeriod)) {
      throw ArgumentError('Target period must match YYYY-MM: $targetPeriod');
    }

    final String resolvedPrior = priorPeriod ?? _previousPeriod(targetPeriod);
    if (!_periodPattern.hasMatch(resolvedPrior)) {
      throw ArgumentError('Prior period must match YYYY-MM: $resolvedPrior');
    }

    final priorBudgets = await _repository.getBudgetsByPeriod(resolvedPrior);
    final targetBudgets = await _repository.getBudgetsByPeriod(targetPeriod);

    final Map<String, BudgetEntity> priorByCategory = {
      for (final b in priorBudgets) b.categoryId: b,
    };

    final List<BudgetEntity> updatedList = [];
    BigInt totalRolloverApplied = BigInt.zero;

    for (final target in targetBudgets) {
      final prior = priorByCategory[target.categoryId];
      if (prior == null) {
        updatedList.add(target);
        continue;
      }

      final rollover = BudgetRolloverEngine.computeRollover(
        baseAllocated: target.allocatedAmount,
        priorAllocated: prior.effectiveAllocated,
        priorSpent: prior.spentAmount,
        maxSurplusCarryForward: maxSurplusCarryForward,
      );

      final updated = await _repository.updateRolloverAmount(
        budgetId: target.id,
        rolloverAmount: rollover.appliedRollover,
      );
      updatedList.add(updated);
      totalRolloverApplied += rollover.appliedRollover;
    }

    return RolloverResultEntity(
      targetPeriod: targetPeriod,
      priorPeriod: resolvedPrior,
      updatedBudgets: updatedList,
      totalRolloverApplied: totalRolloverApplied,
    );
  }

  static String _previousPeriod(String period) {
    final parts = period.split('-');
    final int year = int.parse(parts[0]);
    final int month = int.parse(parts[1]);
    if (month == 1) {
      return '${(year - 1).toString().padLeft(4, '0')}-12';
    }
    return '${year.toString().padLeft(4, '0')}-${(month - 1).toString().padLeft(2, '0')}';
  }
}
