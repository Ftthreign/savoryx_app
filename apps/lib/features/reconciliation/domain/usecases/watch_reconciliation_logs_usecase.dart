import 'package:injectable/injectable.dart';
import 'package:savoryx/features/reconciliation/domain/entities/reconciliation_result_entity.dart';
import 'package:savoryx/features/reconciliation/domain/repositories/reconciliation_repository.dart';

@lazySingleton
class WatchReconciliationLogsUseCase {
  const WatchReconciliationLogsUseCase(this._repository);

  final ReconciliationRepository _repository;

  Stream<List<ReconciliationLogEntity>> call(String accountId) {
    if (accountId.trim().isEmpty) {
      throw ArgumentError('Account ID cannot be empty.');
    }
    return _repository.watchLogsByAccount(accountId);
  }
}
