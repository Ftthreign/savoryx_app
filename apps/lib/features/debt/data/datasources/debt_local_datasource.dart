import 'package:injectable/injectable.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/core/database/daos/debt_dao.dart';

/// Local Drift datasource delegating peer debt and Talangan split-bill queries
/// to [DebtDao].
abstract class DebtLocalDataSource {
  Stream<List<LocalDebt>> watchActiveDebts({
    String? type,
    bool includeSettled = false,
  });

  Future<SplitBillOutcome> createSplitBillTransaction({
    required String accountId,
    String? categoryId,
    required String personName,
    required BigInt personalShare,
    required BigInt talanganAmount,
    String currency = 'IDR',
    BigInt? exchangeRateToBase,
    BigInt? personalBaseAmount,
    BigInt? talanganBaseAmount,
    String? note,
    DateTime? dueDate,
    DateTime? transactionTime,
  });

  Future<DebtSettlementOutcome> settleDebt({
    required String debtId,
    required String accountId,
    BigInt? amount,
  });

  Future<LocalDebt> revertSettlement({
    required String debtId,
    required String accountId,
    required BigInt settledAmount,
    required String settlementTransactionId,
  });
}

@LazySingleton(as: DebtLocalDataSource)
class DebtLocalDataSourceImpl implements DebtLocalDataSource {
  const DebtLocalDataSourceImpl(this._db);

  final AppDatabase _db;

  @override
  Stream<List<LocalDebt>> watchActiveDebts({
    String? type,
    bool includeSettled = false,
  }) {
    return _db.debtDao.watchActiveDebts(
      type: type,
      includeSettled: includeSettled,
    );
  }

  @override
  Future<SplitBillOutcome> createSplitBillTransaction({
    required String accountId,
    String? categoryId,
    required String personName,
    required BigInt personalShare,
    required BigInt talanganAmount,
    String currency = 'IDR',
    BigInt? exchangeRateToBase,
    BigInt? personalBaseAmount,
    BigInt? talanganBaseAmount,
    String? note,
    DateTime? dueDate,
    DateTime? transactionTime,
  }) {
    return _db.debtDao.createSplitBillTransaction(
      accountId: accountId,
      categoryId: categoryId,
      personName: personName,
      personalShare: personalShare,
      talanganAmount: talanganAmount,
      currency: currency,
      exchangeRateToBase: exchangeRateToBase,
      personalBaseAmount: personalBaseAmount,
      talanganBaseAmount: talanganBaseAmount,
      note: note,
      dueDate: dueDate,
      transactionTime: transactionTime,
    );
  }

  @override
  Future<DebtSettlementOutcome> settleDebt({
    required String debtId,
    required String accountId,
    BigInt? amount,
  }) {
    return _db.debtDao.settleDebt(
      debtId: debtId,
      accountId: accountId,
      amount: amount,
    );
  }

  @override
  Future<LocalDebt> revertSettlement({
    required String debtId,
    required String accountId,
    required BigInt settledAmount,
    required String settlementTransactionId,
  }) {
    return _db.debtDao.revertSettlement(
      debtId: debtId,
      accountId: accountId,
      settledAmount: settledAmount,
      settlementTransactionId: settlementTransactionId,
    );
  }
}
