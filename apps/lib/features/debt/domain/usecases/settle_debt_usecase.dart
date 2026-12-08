import 'package:injectable/injectable.dart';
import 'package:savoryx/features/debt/domain/repositories/debt_repository.dart';

/// Single-responsibility use case that settles (fully or partially) a peer debt
/// against a chosen account and returns a reversible receipt.
@lazySingleton
class SettleDebtUseCase {
  const SettleDebtUseCase(this._repository);

  final DebtRepository _repository;

  Future<DebtSettlementReceipt> call({
    required String debtId,
    required String accountId,
    BigInt? amount,
  }) async {
    if (debtId.trim().isEmpty) {
      throw ArgumentError('Debt ID cannot be empty.');
    }
    if (accountId.trim().isEmpty) {
      throw ArgumentError('Account ID cannot be empty.');
    }
    if (amount != null && amount <= BigInt.zero) {
      throw ArgumentError('Settlement amount must be greater than zero.');
    }
    return _repository.settleDebt(
      debtId: debtId,
      accountId: accountId,
      amount: amount,
    );
  }
}
