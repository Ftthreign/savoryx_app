import 'package:drift/drift.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/core/database/daos/outbox_dao.dart';
import 'package:savoryx/core/database/tables/accounts_table.dart';
import 'package:savoryx/core/database/tables/debts_table.dart';
import 'package:savoryx/core/database/tables/transactions_table.dart';
import 'package:savoryx/core/error/exceptions.dart';
import 'package:uuid/uuid.dart';

part 'debt_dao.g.dart';

/// Supported debt directions stored in [LocalDebts.type].
abstract final class DebtRecordType {
  static const String lent = 'LENT';
  static const String borrowed = 'BORROWED';

  static bool isValid(String value) => value == lent || value == borrowed;
}

/// Output of an atomic settlement transaction, including the created ledger tx ID
/// so a user can undo/revert the settlement cleanly if triggered accidentally.
class DebtSettlementOutcome {
  const DebtSettlementOutcome({
    required this.debt,
    required this.accountId,
    required this.settledAmount,
    required this.settlementTransactionId,
  });

  final LocalDebt debt;
  final String accountId;
  final BigInt settledAmount;
  final String settlementTransactionId;
}

/// Output of an atomic Talangan split-bill transaction that records the
/// payer's personal expense, deducts the full paid bill from the account,
/// and creates a `LENT` debt receivable for the fronted share.
class SplitBillOutcome {
  const SplitBillOutcome({
    required this.transactionRecord,
    required this.debt,
    required this.account,
  });

  final LocalTransaction transactionRecord;
  final LocalDebt debt;
  final LocalAccount account;
}

@DriftAccessor(tables: [LocalDebts, LocalAccounts, LocalTransactions])
class DebtDao extends DatabaseAccessor<AppDatabase> with _$DebtDaoMixin {
  DebtDao(super.db);

  static const Uuid _uuid = Uuid();

  /// Emits active (non-deleted) debts, optionally filtered by [type] ('LENT' or 'BORROWED'),
  /// ordered with unsettled records first, nearest due date at top.
  Stream<List<LocalDebt>> watchActiveDebts({
    String? type,
    bool includeSettled = false,
  }) {
    return (select(localDebts)
          ..where((t) {
            Expression<bool> predicate = t.deletedAt.isNull();
            if (type != null) {
              predicate = predicate & t.type.equals(type);
            }
            if (!includeSettled) {
              predicate = predicate & t.isSettled.equals(false);
            }
            return predicate;
          })
          ..orderBy([
            (t) => OrderingTerm.asc(t.isSettled),
            (t) => OrderingTerm(
                  expression: t.dueDate,
                  mode: OrderingMode.asc,
                  nulls: NullsOrder.last,
                ),
            (t) => OrderingTerm.desc(t.createdAt),
          ]))
        .watch();
  }

  Future<List<LocalDebt>> getActiveDebts({
    String? type,
    bool includeSettled = false,
  }) {
    return (select(localDebts)
          ..where((t) {
            Expression<bool> predicate = t.deletedAt.isNull();
            if (type != null) {
              predicate = predicate & t.type.equals(type);
            }
            if (!includeSettled) {
              predicate = predicate & t.isSettled.equals(false);
            }
            return predicate;
          })
          ..orderBy([
            (t) => OrderingTerm.asc(t.isSettled),
            (t) => OrderingTerm(
                  expression: t.dueDate,
                  mode: OrderingMode.asc,
                  nulls: NullsOrder.last,
                ),
            (t) => OrderingTerm.desc(t.createdAt),
          ]))
        .get();
  }

  Future<LocalDebt?> getDebtById(String id) {
    return (select(localDebts)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  /// Inserts a new debt/talangan record and enqueues an outbox mutation.
  Future<LocalDebt> createDebt(LocalDebtsCompanion companion) {
    final type = companion.type.value;
    if (!DebtRecordType.isValid(type)) {
      throw ValidationException('Invalid debt type: $type');
    }
    if (companion.totalAmount.value <= BigInt.zero) {
      throw const ValidationException(
        'Debt totalAmount must be greater than zero.',
      );
    }
    if (companion.remainingAmount.value < BigInt.zero ||
        companion.remainingAmount.value > companion.totalAmount.value) {
      throw const ValidationException(
        'Debt remainingAmount must be between 0 and totalAmount.',
      );
    }

    return transaction<LocalDebt>(() async {
      await into(localDebts).insert(companion);
      final inserted = await getDebtById(companion.id.value);
      if (inserted == null) {
        throw const DatabaseException(
          'Failed to reload inserted debt.',
          code: 'DEBT_INSERT_FAILED',
        );
      }

      if (!inserted.isSynced) {
        await db.outboxDao.enqueueDebtMutation(
          debt: inserted,
          operation: OutboxOperation.create,
        );
      }
      return inserted;
    });
  }

  /// Atomically settles (full or partial) [debtId] against [accountId], updates
  /// account balance, appends a settlement ledger transaction, and enqueues outbox entries.
  Future<DebtSettlementOutcome> settleDebt({
    required String debtId,
    required String accountId,
    BigInt? amount,
    DateTime? now,
  }) {
    return transaction<DebtSettlementOutcome>(() async {
      final debt = await getDebtById(debtId);
      if (debt == null || debt.deletedAt != null) {
        throw const DatabaseException(
          'Debt record not found.',
          code: 'DEBT_NOT_FOUND',
        );
      }
      if (debt.isSettled || debt.remainingAmount <= BigInt.zero) {
        throw const ValidationException('Debt is already settled.');
      }

      final settleAmount = amount ?? debt.remainingAmount;
      if (settleAmount <= BigInt.zero) {
        throw const ValidationException(
          'Settlement amount must be greater than zero.',
        );
      }
      if (settleAmount > debt.remainingAmount) {
        throw const ValidationException(
          'Settlement amount exceeds remaining debt.',
        );
      }

      final account = await (select(localAccounts)
            ..where((t) => t.id.equals(accountId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      if (account == null) {
        throw const DatabaseException(
          'Target settlement account not found.',
          code: 'ACCOUNT_NOT_FOUND',
        );
      }

      final bool isLent = debt.type == DebtRecordType.lent;
      if (!isLent && account.balance < settleAmount) {
        throw const ValidationException(
          'Insufficient account balance to repay debt.',
        );
      }

      final timestamp = (now ?? DateTime.now()).toUtc();
      final newRemaining = debt.remainingAmount - settleAmount;
      final nowSettled = newRemaining == BigInt.zero;

      await (update(localDebts)..where((t) => t.id.equals(debtId))).write(
        LocalDebtsCompanion(
          remainingAmount: Value(newRemaining),
          isSettled: Value(nowSettled),
          updatedAt: Value(timestamp),
          isSynced: const Value(false),
        ),
      );

      final newAccountBalance =
          isLent ? account.balance + settleAmount : account.balance - settleAmount;
      await (update(localAccounts)..where((t) => t.id.equals(accountId))).write(
        LocalAccountsCompanion(
          balance: Value(newAccountBalance),
          updatedAt: Value(timestamp),
          isSynced: const Value(false),
        ),
      );

      final settlementTxId = _uuid.v7();
      final txType = isLent ? 'INCOME' : 'EXPENSE';
      final notePrefix = isLent ? 'Pelunasan Piutang' : 'Pembayaran Hutang';

      await into(localTransactions).insert(
        LocalTransactionsCompanion.insert(
          id: settlementTxId,
          accountId: accountId,
          amount: settleAmount,
          currency: Value(account.currency),
          baseAmount: settleAmount,
          type: txType,
          transactionTime: timestamp,
          note: Value('$notePrefix: ${debt.personName}'),
          isTalangan: const Value(true),
          createdAt: timestamp,
          updatedAt: timestamp,
        ),
      );

      final updatedDebt = await (select(localDebts)
            ..where((t) => t.id.equals(debtId)))
          .getSingle();
      final updatedAccount = await (select(localAccounts)
            ..where((t) => t.id.equals(accountId)))
          .getSingle();
      final insertedTx = await (select(localTransactions)
            ..where((t) => t.id.equals(settlementTxId)))
          .getSingle();

      await db.outboxDao.enqueueDebtMutation(
        debt: updatedDebt,
        operation: OutboxOperation.update,
      );
      await db.outboxDao.enqueueAccountMutation(
        account: updatedAccount,
        operation: OutboxOperation.update,
      );
      await db.outboxDao.enqueueTransactionMutation(
        transactionRecord: insertedTx,
        operation: OutboxOperation.create,
      );

      return DebtSettlementOutcome(
        debt: updatedDebt,
        accountId: accountId,
        settledAmount: settleAmount,
        settlementTransactionId: settlementTxId,
      );
    });
  }

  /// Atomically reverts a previous debt settlement:
  /// 1. Restores `remainingAmount += settledAmount` and sets `isSettled = false`.
  /// 2. Reverses the balance delta on the target account (`-settledAmount` for LENT, `+settledAmount` for BORROWED).
  /// 3. Soft-deletes the settlement ledger transaction.
  /// 4. Enqueues `DEBT`, `ACCOUNT`, and `TRANSACTION` (tombstone) outbox entries.
  Future<LocalDebt> revertSettlement({
    required String debtId,
    required String accountId,
    required BigInt settledAmount,
    required String settlementTransactionId,
    DateTime? now,
  }) {
    if (settledAmount <= BigInt.zero) {
      throw const ValidationException(
        'Reverted settlement amount must be greater than zero.',
      );
    }

    return transaction<LocalDebt>(() async {
      final debt = await getDebtById(debtId);
      if (debt == null || debt.deletedAt != null) {
        throw const DatabaseException(
          'Debt record not found.',
          code: 'DEBT_NOT_FOUND',
        );
      }

      final account = await (select(localAccounts)
            ..where((t) => t.id.equals(accountId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      if (account == null) {
        throw const DatabaseException(
          'Target settlement account not found.',
          code: 'ACCOUNT_NOT_FOUND',
        );
      }

      final settlementTx = await (select(localTransactions)
            ..where((t) =>
                t.id.equals(settlementTransactionId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      if (settlementTx == null) {
        throw const DatabaseException(
          'Settlement transaction not found or already reverted.',
          code: 'SETTLEMENT_TX_NOT_FOUND',
        );
      }

      final restoredRemaining = debt.remainingAmount + settledAmount;
      if (restoredRemaining > debt.totalAmount) {
        throw const ValidationException(
          'Reverted remaining amount cannot exceed original debt totalAmount.',
        );
      }

      final timestamp = (now ?? DateTime.now()).toUtc();
      await (update(localDebts)..where((t) => t.id.equals(debtId))).write(
        LocalDebtsCompanion(
          remainingAmount: Value(restoredRemaining),
          isSettled: const Value(false),
          updatedAt: Value(timestamp),
          isSynced: const Value(false),
        ),
      );

      final bool isLent = debt.type == DebtRecordType.lent;
      final restoredAccountBalance = isLent
          ? account.balance - settledAmount
          : account.balance + settledAmount;
      await (update(localAccounts)..where((t) => t.id.equals(accountId))).write(
        LocalAccountsCompanion(
          balance: Value(restoredAccountBalance),
          updatedAt: Value(timestamp),
          isSynced: const Value(false),
        ),
      );

      await (update(localTransactions)
            ..where((t) => t.id.equals(settlementTransactionId)))
          .write(
        LocalTransactionsCompanion(
          deletedAt: Value(timestamp),
          updatedAt: Value(timestamp),
          isSynced: const Value(false),
        ),
      );

      final updatedDebt = await (select(localDebts)
            ..where((t) => t.id.equals(debtId)))
          .getSingle();
      final updatedAccount = await (select(localAccounts)
            ..where((t) => t.id.equals(accountId)))
          .getSingle();
      final tombstonedTx = await (select(localTransactions)
            ..where((t) => t.id.equals(settlementTransactionId)))
          .getSingle();

      await db.outboxDao.enqueueDebtMutation(
        debt: updatedDebt,
        operation: OutboxOperation.update,
      );
      await db.outboxDao.enqueueAccountMutation(
        account: updatedAccount,
        operation: OutboxOperation.update,
      );
      await db.outboxDao.enqueueTransactionMutation(
        transactionRecord: tombstonedTx,
        operation: OutboxOperation.delete,
      );

      return updatedDebt;
    });
  }

  /// Atomically records a Talangan split-bill expense:
  /// 1. Deducts full bill paid up-front (`personalBase + talanganBase`) from [accountId].
  /// 2. Inserts a personal `EXPENSE` [LocalTransaction] with `amount = personalShare` and `isTalangan = true`.
  /// 3. Inserts a `LENT` [LocalDebt] receivable for `personName` with `talanganBase`.
  /// 4. Enqueues `TRANSACTION`, `ACCOUNT`, and `DEBT` outbox mutations.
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
    final trimmedName = personName.trim();
    if (trimmedName.isEmpty) {
      throw const ValidationException('Person name is required for Talangan split.');
    }
    if (personalShare < BigInt.zero) {
      throw const ValidationException('Personal share cannot be negative.');
    }
    if (talanganAmount <= BigInt.zero) {
      throw const ValidationException(
        'Talangan receivable amount must be greater than zero.',
      );
    }

    final effectivePersonalBase = personalBaseAmount ?? personalShare;
    final effectiveTalanganBase = talanganBaseAmount ?? talanganAmount;
    if (effectivePersonalBase < BigInt.zero || effectiveTalanganBase <= BigInt.zero) {
      throw const ValidationException('Base split amounts must be valid and non-negative.');
    }

    return transaction<SplitBillOutcome>(() async {
      final account = await (select(localAccounts)
            ..where((t) => t.id.equals(accountId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      if (account == null) {
        throw const DatabaseException(
          'Source account not found.',
          code: 'ACCOUNT_NOT_FOUND',
        );
      }

      final timestamp = (transactionTime ?? DateTime.now()).toUtc();
      final txId = _uuid.v7();
      final debtId = _uuid.v7();
      final resolvedNote = (note != null && note.trim().isNotEmpty)
          ? note.trim()
          : 'Talangan split with $trimmedName';

      final totalPaidOutOfPocket = effectivePersonalBase + effectiveTalanganBase;
      final newAccountBalance = account.balance - totalAccountOrBaseDelta(
        accountCurrency: account.currency,
        txCurrency: currency,
        txTotal: personalShare + talanganAmount,
        baseTotal: totalPaidOutOfPocket,
      );

      await (update(localAccounts)..where((t) => t.id.equals(accountId))).write(
        LocalAccountsCompanion(
          balance: Value(newAccountBalance),
          updatedAt: Value(timestamp),
          isSynced: const Value(false),
        ),
      );

      await into(localTransactions).insert(
        LocalTransactionsCompanion.insert(
          id: txId,
          accountId: accountId,
          categoryId: Value(categoryId),
          amount: personalShare,
          currency: Value(currency),
          exchangeRateToBase: Value(
            exchangeRateToBase ?? BigInt.from(1000000),
          ),
          baseAmount: effectivePersonalBase,
          type: 'EXPENSE',
          transactionTime: timestamp,
          note: Value(resolvedNote),
          isTalangan: const Value(true),
          createdAt: timestamp,
          updatedAt: timestamp,
        ),
      );

      await into(localDebts).insert(
        LocalDebtsCompanion.insert(
          id: debtId,
          accountId: Value(accountId),
          transactionId: Value(txId),
          personName: trimmedName,
          type: DebtRecordType.lent,
          totalAmount: effectiveTalanganBase,
          remainingAmount: effectiveTalanganBase,
          dueDate: Value(dueDate?.toUtc()),
          note: Value(resolvedNote),
          isSettled: const Value(false),
          createdAt: timestamp,
          updatedAt: timestamp,
        ),
      );

      final insertedTx = await (select(localTransactions)
            ..where((t) => t.id.equals(txId)))
          .getSingle();
      final insertedDebt = await (select(localDebts)
            ..where((t) => t.id.equals(debtId)))
          .getSingle();
      final updatedAccount = await (select(localAccounts)
            ..where((t) => t.id.equals(accountId)))
          .getSingle();

      await db.outboxDao.enqueueTransactionMutation(
        transactionRecord: insertedTx,
        operation: OutboxOperation.create,
      );
      await db.outboxDao.enqueueAccountMutation(
        account: updatedAccount,
        operation: OutboxOperation.update,
      );
      await db.outboxDao.enqueueDebtMutation(
        debt: insertedDebt,
        operation: OutboxOperation.create,
      );

      if (categoryId != null && effectivePersonalBase > BigInt.zero) {
        final period =
            '${timestamp.year.toString().padLeft(4, '0')}-${timestamp.month.toString().padLeft(2, '0')}';
        await db.budgetDao.addSpentAmount(
          period: period,
          categoryId: categoryId,
          delta: effectivePersonalBase,
        );
      }

      return SplitBillOutcome(
        transactionRecord: insertedTx,
        debt: insertedDebt,
        account: updatedAccount,
      );
    });
  }

  /// Resolves the delta applied to the account balance using transaction currency
  /// when it matches the account currency, and converted base currency otherwise.
  static BigInt totalAccountOrBaseDelta({
    required String accountCurrency,
    required String txCurrency,
    required BigInt txTotal,
    required BigInt baseTotal,
  }) {
    if (accountCurrency.toUpperCase() == txCurrency.toUpperCase()) {
      return txTotal;
    }
    return baseTotal;
  }

  /// Soft-deletes a debt record using the tombstone pattern.
  Future<void> softDeleteDebt(String debtId) {
    return transaction<void>(() async {
      final existing = await getDebtById(debtId);
      if (existing == null || existing.deletedAt != null) {
        throw const DatabaseException(
          'Debt record not found.',
          code: 'DEBT_NOT_FOUND',
        );
      }

      final now = DateTime.now().toUtc();
      await (update(localDebts)..where((t) => t.id.equals(debtId))).write(
        LocalDebtsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );

      final tombstoned = await getDebtById(debtId);
      if (tombstoned != null) {
        await db.outboxDao.enqueueDebtMutation(
          debt: tombstoned,
          operation: OutboxOperation.delete,
        );
      }
    });
  }
}
