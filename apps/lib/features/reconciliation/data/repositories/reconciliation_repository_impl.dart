import 'package:injectable/injectable.dart';
import 'package:savoryx/features/reconciliation/data/datasources/reconciliation_local_datasource.dart';
import 'package:savoryx/features/reconciliation/data/services/reconciliation_adjustment_pipeline.dart';
import 'package:savoryx/features/reconciliation/domain/entities/reconciliation_result_entity.dart';
import 'package:savoryx/features/reconciliation/domain/repositories/reconciliation_repository.dart';

@LazySingleton(as: ReconciliationRepository)
class ReconciliationRepositoryImpl implements ReconciliationRepository {
  ReconciliationRepositoryImpl(
    this._pipeline,
    this._localDataSource,
  );

  final ReconciliationAdjustmentPipeline _pipeline;
  final ReconciliationLocalDataSource _localDataSource;

  @override
  Future<ReconciliationResultEntity> reconcileAccount({
    required String accountId,
    required BigInt physicalBalance,
    String notes = '',
  }) async {
    final pipelineResult = await _pipeline.execute(
      accountId: accountId,
      physicalBalance: physicalBalance,
      notes: notes,
    );
    final outcome = pipelineResult.outcome;

    return ReconciliationResultEntity(
      logId: outcome.logId,
      accountId: outcome.accountId,
      previousBalance: outcome.previousBalance,
      physicalBalance: outcome.physicalBalance,
      difference: outcome.difference,
      totalAllocatedVaults: pipelineResult.totalAllocatedVaults,
      isOverAllocated: pipelineResult.isOverAllocated,
      adjustmentTransactionId: outcome.adjustmentTransactionId,
      reconciledAt: outcome.reconciledAt,
    );
  }

  @override
  Stream<List<ReconciliationLogEntity>> watchLogsByAccount(String accountId) {
    return _localDataSource.watchLogs(accountId).map(
          (rows) => rows
              .map(
                (row) => ReconciliationLogEntity(
                  id: row.id,
                  accountId: row.accountId,
                  adjustmentTransactionId: row.adjustmentTransactionId,
                  previousBalance: row.previousBalance,
                  physicalBalance: row.physicalBalance,
                  difference: row.difference,
                  notes: row.notes,
                  reconciledAt: row.reconciledAt,
                ),
              )
              .toList(),
        );
  }
}
