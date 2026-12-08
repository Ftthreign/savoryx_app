import 'package:injectable/injectable.dart';
import 'package:savoryx/features/reconciliation/domain/entities/reconciliation_result_entity.dart';
import 'package:savoryx/features/reconciliation/domain/repositories/reconciliation_repository.dart';

@lazySingleton
class ReconcileAccountBalanceUseCase {
  const ReconcileAccountBalanceUseCase(this._repository);

  final ReconciliationRepository _repository;

  Future<ReconciliationResultEntity> call({
    required String accountId,
    required BigInt physicalBalance,
    String notes = '',
  }) {
    if (accountId.trim().isEmpty) {
      throw ArgumentError('Account ID cannot be empty.');
    }
    if (physicalBalance < BigInt.zero) {
      throw ArgumentError('Physical balance cannot be negative.');
    }
    return _repository.reconcileAccount(
      accountId: accountId,
      physicalBalance: physicalBalance,
      notes: notes,
    );
  }
}
