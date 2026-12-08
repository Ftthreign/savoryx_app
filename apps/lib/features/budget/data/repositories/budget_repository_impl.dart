import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/features/budget/data/datasources/budget_local_datasource.dart';
import 'package:savoryx/features/budget/domain/entities/budget_entity.dart';
import 'package:savoryx/features/budget/domain/repositories/budget_repository.dart';

@LazySingleton(as: BudgetRepository)
class BudgetRepositoryImpl implements BudgetRepository {
  const BudgetRepositoryImpl(this._localDataSource);

  final BudgetLocalDataSource _localDataSource;

  @override
  Stream<List<BudgetEntity>> watchBudgetsByPeriod(String period) {
    return _localDataSource
        .watchBudgetByPeriod(period)
        .map((rows) => rows.map(_mapToEntity).toList(growable: false));
  }

  @override
  Future<List<BudgetEntity>> getBudgetsByPeriod(String period) async {
    final rows = await _localDataSource.getBudgetsByPeriod(period);
    return rows.map(_mapToEntity).toList(growable: false);
  }

  @override
  Future<BudgetEntity> upsertBudget(BudgetEntity budget) async {
    final saved = await _localDataSource.upsertBudget(
      LocalBudgetsCompanion.insert(
        id: budget.id,
        categoryId: budget.categoryId,
        period: budget.period,
        allocatedAmount: budget.allocatedAmount,
        spentAmount: Value(budget.spentAmount),
        rolloverAmount: Value(budget.rolloverAmount),
        isActive: Value(budget.isActive),
        createdAt: budget.createdAt,
        updatedAt: budget.updatedAt,
        deletedAt: Value(budget.deletedAt),
        isSynced: Value(budget.isSynced),
      ),
    );
    return _mapToEntity(saved);
  }

  @override
  Future<BudgetEntity> updateRolloverAmount({
    required String budgetId,
    required BigInt rolloverAmount,
  }) async {
    final saved = await _localDataSource.updateRolloverAmount(
      budgetId: budgetId,
      rolloverAmount: rolloverAmount,
    );
    return _mapToEntity(saved);
  }

  BudgetEntity _mapToEntity(LocalBudget row) {
    return BudgetEntity(
      id: row.id,
      categoryId: row.categoryId,
      period: row.period,
      allocatedAmount: row.allocatedAmount,
      spentAmount: row.spentAmount,
      rolloverAmount: row.rolloverAmount,
      isActive: row.isActive,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      deletedAt: row.deletedAt,
      isSynced: row.isSynced,
    );
  }
}
