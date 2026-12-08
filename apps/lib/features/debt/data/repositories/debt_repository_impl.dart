import 'package:injectable/injectable.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/features/debt/data/datasources/debt_local_datasource.dart';
import 'package:savoryx/features/debt/domain/entities/debt_entity.dart';
import 'package:savoryx/features/debt/domain/repositories/debt_repository.dart';

@LazySingleton(as: DebtRepository)
class DebtRepositoryImpl implements DebtRepository {
  const DebtRepositoryImpl(this._localDataSource);

  final DebtLocalDataSource _localDataSource;

  @override
  Stream<List<DebtEntity>> watchDebts({
    DebtType? type,
    bool includeSettled = false,
  }) {
    return _localDataSource
        .watchActiveDebts(
          type: type?.toDbString(),
          includeSettled: includeSettled,
        )
        .map((rows) => rows.map(_mapToEntity).toList(growable: false));
  }

  @override
  Future<void> createSplitBillTransaction(SplitBillRequest request) async {
    await _localDataSource.createSplitBillTransaction(
      accountId: request.accountId,
      categoryId: request.categoryId,
      personName: request.personName,
      personalShare: request.personalShare,
      talanganAmount: request.talanganAmount,
      currency: request.currency,
      exchangeRateToBase: request.exchangeRateToBase,
      personalBaseAmount: request.personalBaseAmount,
      talanganBaseAmount: request.talanganBaseAmount,
      note: request.note,
      dueDate: request.dueDate,
      transactionTime: request.transactionTime,
    );
  }

  @override
  Future<DebtSettlementReceipt> settleDebt({
    required String debtId,
    required String accountId,
    BigInt? amount,
  }) async {
    final outcome = await _localDataSource.settleDebt(
      debtId: debtId,
      accountId: accountId,
      amount: amount,
    );
    return DebtSettlementReceipt(
      debt: _mapToEntity(outcome.debt),
      accountId: outcome.accountId,
      settledAmount: outcome.settledAmount,
      settlementTransactionId: outcome.settlementTransactionId,
    );
  }

  @override
  Future<DebtEntity> revertSettlement(DebtSettlementReceipt receipt) async {
    final reverted = await _localDataSource.revertSettlement(
      debtId: receipt.debt.id,
      accountId: receipt.accountId,
      settledAmount: receipt.settledAmount,
      settlementTransactionId: receipt.settlementTransactionId,
    );
    return _mapToEntity(reverted);
  }

  DebtEntity _mapToEntity(LocalDebt row) {
    return DebtEntity(
      id: row.id,
      accountId: row.accountId,
      transactionId: row.transactionId,
      personName: row.personName,
      type: DebtType.fromDbString(row.type),
      totalAmount: row.totalAmount,
      remainingAmount: row.remainingAmount,
      dueDate: row.dueDate,
      note: row.note,
      isSettled: row.isSettled,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      deletedAt: row.deletedAt,
      isSynced: row.isSynced,
    );
  }
}
