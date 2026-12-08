import 'package:injectable/injectable.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/core/database/daos/reconciliation_dao.dart';
import 'package:savoryx/core/utils/balance_segregator.dart';
import 'package:savoryx/features/reconciliation/data/datasources/reconciliation_local_datasource.dart';

/// Enriched pipeline output combining the atomic ledger reconciliation outcome
/// with vault over-allocation status.
class ReconciliationPipelineResult {
  const ReconciliationPipelineResult({
    required this.outcome,
    required this.totalAllocatedVaults,
    required this.isOverAllocated,
  });

  final ReconciliationOutcome outcome;
  final BigInt totalAllocatedVaults;
  final bool isOverAllocated;
}

/// Offline-first pipeline that reconciles physical account balances atomically
/// via [ReconciliationLocalDataSource] without altering historical ledger rows.
@lazySingleton
class ReconciliationAdjustmentPipeline {
  ReconciliationAdjustmentPipeline(
    this._localDataSource,
    this._database,
  );

  final ReconciliationLocalDataSource _localDataSource;
  final AppDatabase _database;

  Future<ReconciliationPipelineResult> execute({
    required String accountId,
    required BigInt physicalBalance,
    String notes = '',
  }) async {
    final outcome = await _localDataSource.reconcile(
      accountId: accountId,
      physicalBalance: physicalBalance,
      notes: notes,
    );

    final totalAllocated =
        await _database.vaultDao.getAccountTotalVaultsBalance(accountId);
    final segregation = BalanceSegregator.segregate(
      physicalBalance: outcome.physicalBalance,
      vaultBalances: [totalAllocated],
    );

    return ReconciliationPipelineResult(
      outcome: outcome,
      totalAllocatedVaults: totalAllocated,
      isOverAllocated: segregation.isOverAllocated,
    );
  }
}
