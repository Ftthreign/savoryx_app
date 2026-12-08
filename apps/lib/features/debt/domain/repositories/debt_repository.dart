import 'package:savoryx/features/debt/domain/entities/debt_entity.dart';

/// Pure Dart input contract for atomically recording a Talangan split-bill
/// expense and its corresponding lent receivable.
class SplitBillRequest {
  const SplitBillRequest({
    required this.accountId,
    this.categoryId,
    required this.personName,
    required this.personalShare,
    required this.talanganAmount,
    this.currency = 'IDR',
    this.exchangeRateToBase,
    this.personalBaseAmount,
    this.talanganBaseAmount,
    this.note,
    this.dueDate,
    this.transactionTime,
  });

  final String accountId;
  final String? categoryId;
  final String personName;
  final BigInt personalShare;
  final BigInt talanganAmount;
  final String currency;
  final BigInt? exchangeRateToBase;
  final BigInt? personalBaseAmount;
  final BigInt? talanganBaseAmount;
  final String? note;
  final DateTime? dueDate;
  final DateTime? transactionTime;
}

/// Pure Dart receipt returned after settling a peer debt atomically,
/// containing all metadata required to undo/revert the settlement cleanly.
class DebtSettlementReceipt {
  const DebtSettlementReceipt({
    required this.debt,
    required this.accountId,
    required this.settledAmount,
    required this.settlementTransactionId,
  });

  final DebtEntity debt;
  final String accountId;
  final BigInt settledAmount;
  final String settlementTransactionId;
}

/// Abstract domain repository for Peer Debt & Talangan Split Bill operations.
abstract class DebtRepository {
  Stream<List<DebtEntity>> watchDebts({
    DebtType? type,
    bool includeSettled = false,
  });

  Future<void> createSplitBillTransaction(SplitBillRequest request);

  Future<DebtSettlementReceipt> settleDebt({
    required String debtId,
    required String accountId,
    BigInt? amount,
  });

  Future<DebtEntity> revertSettlement(DebtSettlementReceipt receipt);
}
