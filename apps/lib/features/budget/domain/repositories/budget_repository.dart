import 'package:savoryx/features/budget/domain/entities/budget_entity.dart';

/// Abstract domain repository for monthly rolling budget persistence.
abstract class BudgetRepository {
  Stream<List<BudgetEntity>> watchBudgetsByPeriod(String period);

  Future<List<BudgetEntity>> getBudgetsByPeriod(String period);

  Future<BudgetEntity> upsertBudget(BudgetEntity budget);

  Future<BudgetEntity> updateRolloverAmount({
    required String budgetId,
    required BigInt rolloverAmount,
  });
}
