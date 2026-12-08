import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/core/error/exceptions.dart';
import 'package:savoryx/features/transaction/domain/entities/transaction_entity.dart';

abstract interface class TransactionLocalDataSource {
  Future<void> createTransaction(TransactionEntity transaction);
  Stream<List<TransactionEntity>> watchRecentTransactions({int limit = 50});
  Future<void> deleteTransaction(String id);
  Future<TransactionEntity?> getTransactionById(String id);
}

abstract interface class TransactionSyncLocalDataSource {
  Future<List<TransactionEntity>> getPendingSyncRecords();
  Future<void> markAsSynced(List<String> ids);
  Future<void> reconcileRemoteTombstones(List<String> deletedIds);
}

@LazySingleton(as: TransactionLocalDataSource)
class TransactionLocalDataSourceImpl
    implements TransactionLocalDataSource, TransactionSyncLocalDataSource {
  final AppDatabase _db;

  TransactionLocalDataSourceImpl(this._db);

  @override
  Future<void> createTransaction(TransactionEntity transaction) async {
    if (transaction.type == TransactionType.reconciliationAdjustment) {
      throw const ValidationException(
        'Reconciliation adjustments must be created via ReconciliationDao.',
      );
    }
    final delta = transaction.type == TransactionType.income
        ? BigInt.from(transaction.amount)
        : -BigInt.from(transaction.amount);
    final BigInt? destDelta = transaction.type == TransactionType.transfer &&
            transaction.destinationAccountId != null
        ? BigInt.from(transaction.amount)
        : null;

    final companion = LocalTransactionsCompanion(
      id: Value(transaction.id),
      accountId: Value(transaction.accountId),
      destinationAccountId: Value(transaction.destinationAccountId),
      categoryId: Value(transaction.categoryId),
      amount: Value(BigInt.from(transaction.amount)),
      currency: Value(transaction.currency),
      exchangeRateToBase: Value(transaction.exchangeRateToBase ?? BigInt.from(1000000)),
      baseAmount: Value(transaction.baseAmount ?? BigInt.from(transaction.amount)),
      type: Value(transaction.type.toDbString()),
      transactionTime: Value(transaction.transactionDate),
      note: Value(transaction.note.isEmpty ? null : transaction.note),
      isTalangan: Value(transaction.isTalangan),
      createdAt: Value(transaction.createdAt),
      updatedAt: Value(transaction.updatedAt),
      deletedAt: Value(transaction.deletedAt),
      isSynced: Value(transaction.isSynced),
    );

    await _db.transactionDao.createTransactionWithBalanceAdjustment(
      transactionCompanion: companion,
      accountId: transaction.accountId,
      balanceDelta: delta,
      destinationAccountId: transaction.destinationAccountId,
      destinationBalanceDelta: destDelta,
    );

    final String? categoryId = transaction.categoryId;
    if (transaction.type == TransactionType.expense && categoryId != null) {
      final dt = transaction.transactionDate.toUtc();
      final period = '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}';
      await _db.budgetDao.addSpentAmount(
        period: period,
        categoryId: categoryId,
        delta: transaction.baseAmount ?? BigInt.from(transaction.amount),
      );
    }
  }

  @override
  Stream<List<TransactionEntity>> watchRecentTransactions({int limit = 50}) {
    return _db.transactionDao
        .watchRecentTransactions(limit: limit)
        .map((records) => records.map(_mapToEntity).toList());
  }

  @override
  Future<void> deleteTransaction(String id) async {
    final existing = await _db.transactionDao.getTransactionById(id);
    if (existing == null) {
      throw StateError('Cannot delete: Transaction with ID $id not found');
    }

    final reversalDelta =
        existing.type == 'INCOME' ? -existing.amount : existing.amount;
    final BigInt? destReversalDelta = existing.type == 'TRANSFER' &&
            existing.destinationAccountId != null
        ? -existing.amount
        : null;

    await _db.transactionDao.softDeleteTransactionWithBalanceReversal(
      transactionId: id,
      accountId: existing.accountId,
      balanceReversalDelta: reversalDelta,
      destinationAccountId: existing.destinationAccountId,
      destinationReversalDelta: destReversalDelta,
    );

    final String? categoryId = existing.categoryId;
    if (existing.type == 'EXPENSE' && categoryId != null) {
      final dt = existing.transactionTime.toUtc();
      final period = '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}';
      await _db.budgetDao.addSpentAmount(
        period: period,
        categoryId: categoryId,
        delta: -existing.baseAmount,
      );
    }
  }

  @override
  Future<TransactionEntity?> getTransactionById(String id) async {
    final record = await _db.transactionDao.getTransactionById(id);
    return record != null ? _mapToEntity(record) : null;
  }

  @override
  Future<List<TransactionEntity>> getPendingSyncRecords() async {
    final records = await _db.transactionDao.getPendingSyncTransactions();
    return records.map(_mapToEntity).toList();
  }

  @override
  Future<void> markAsSynced(List<String> ids) {
    return _db.transactionDao.markTransactionsAsSynced(ids);
  }

  @override
  Future<void> reconcileRemoteTombstones(List<String> deletedIds) {
    return _db.transactionDao.reconcileRemoteTombstones(deletedIds);
  }

  TransactionEntity _mapToEntity(LocalTransaction tx) {
    return TransactionEntity(
      id: tx.id,
      accountId: tx.accountId,
      destinationAccountId: tx.destinationAccountId,
      categoryId: tx.categoryId,
      amount:
          tx.amount.isValidInt ? tx.amount.toInt() : tx.amount.abs().toInt(),
      type: TransactionType.fromString(tx.type),
      note: tx.note ?? '',
      isTalangan: tx.isTalangan,
      currency: tx.currency,
      exchangeRateToBase: tx.exchangeRateToBase,
      baseAmount: tx.baseAmount,
      transactionDate: tx.transactionTime,
      isSynced: tx.isSynced,
      createdAt: tx.createdAt,
      updatedAt: tx.updatedAt,
      deletedAt: tx.deletedAt,
    );
  }
}
