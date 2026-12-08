import 'package:savoryx/features/reconciliation/domain/entities/reconciliation_result_entity.dart';

abstract interface class ReconciliationRepository {
  Future<ReconciliationResultEntity> reconcileAccount({
    required String accountId,
    required BigInt physicalBalance,
    String notes = '',
  });

  Stream<List<ReconciliationLogEntity>> watchLogsByAccount(String accountId);
}
