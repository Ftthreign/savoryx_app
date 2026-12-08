import 'package:injectable/injectable.dart';
import 'package:savoryx/core/database/app_database.dart';

/// Local Drift datasource wrapping [AppDatabase.budgetDao].
abstract class BudgetLocalDataSource {
  Stream<List<LocalBudget>> watchBudgetByPeriod(String period);

  Future<List<LocalBudget>> getBudgetsByPeriod(String period);

  Future<LocalBudget> upsertBudget(LocalBudgetsCompanion companion);

  Future<LocalBudget> updateRolloverAmount({
    required String budgetId,
    required BigInt rolloverAmount,
  });
}

@LazySingleton(as: BudgetLocalDataSource)
class BudgetLocalDataSourceImpl implements BudgetLocalDataSource {
  const BudgetLocalDataSourceImpl(this._db);

  final AppDatabase _db;

  @override
  Stream<List<LocalBudget>> watchBudgetByPeriod(String period) {
    return _db.budgetDao.watchBudgetByPeriod(period);
  }

  @override
  Future<List<LocalBudget>> getBudgetsByPeriod(String period) {
    return _db.budgetDao.getBudgetsByPeriod(period);
  }

  @override
  Future<LocalBudget> upsertBudget(LocalBudgetsCompanion companion) {
    return _db.budgetDao.upsertBudget(companion);
  }

  @override
  Future<LocalBudget> updateRolloverAmount({
    required String budgetId,
    required BigInt rolloverAmount,
  }) {
    return _db.budgetDao.updateRolloverAmount(
      budgetId: budgetId,
      rolloverAmount: rolloverAmount,
    );
  }
}
