import 'package:injectable/injectable.dart';
import 'package:savoryx/features/debt/domain/entities/debt_entity.dart';
import 'package:savoryx/features/debt/domain/repositories/debt_repository.dart';

/// Single-responsibility use case that reverts a prior debt settlement
/// atomically (e.g. when the user taps Undo on the confirmation SnackBar).
@lazySingleton
class RevertSettlementUseCase {
  const RevertSettlementUseCase(this._repository);

  final DebtRepository _repository;

  Future<DebtEntity> call(DebtSettlementReceipt receipt) {
    return _repository.revertSettlement(receipt);
  }
}
