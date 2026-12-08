import 'package:drift/drift.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/core/database/daos/outbox_dao.dart';
import 'package:savoryx/core/database/tables/accounts_table.dart';
import 'package:savoryx/core/database/tables/categories_table.dart';
import 'package:savoryx/core/database/tables/reconciliation_logs_table.dart';
import 'package:savoryx/core/database/tables/transactions_table.dart';
import 'package:savoryx/core/error/exceptions.dart';
import 'package:uuid/uuid.dart';

part 'reconciliation_dao.g.dart';

/// System transaction type persisted for balance reconciliation audits.
abstract final class ReconciliationTransactionType {
  static const String adjustment = 'RECONCILIATION_ADJUSTMENT';
  static const String systemCategoryName = 'Penyesuaian Saldo';
  static const String surplusNote = 'RECONCILIATION_SURPLUS';
  static const String deficitNote = 'RECONCILIATION_DEFICIT';
}

/// Immutable result of a completed local reconciliation.
class ReconciliationOutcome {
  const ReconciliationOutcome({
    required this.accountId,
    required this.previousBalance,
    required this.physicalBalance,
    required this.difference,
    required this.logId,
    required this.reconciledAt,
    this.adjustmentTransactionId,
  });

  final String accountId;
  final BigInt previousBalance;
  final BigInt physicalBalance;

  /// Signed variance: positive = surplus, negative = deficit, zero = balanced.
  final BigInt difference;
  final String logId;
  final DateTime reconciledAt;

  /// Null when the physical balance already matched the book balance.
  final String? adjustmentTransactionId;

  bool get hasAdjustment => adjustmentTransactionId != null;
}

/// Executes physical balance audits atomically while preserving ledger history.
///
/// Historical transactions are never updated or deleted: a variance is recorded
/// as a brand-new `RECONCILIATION_ADJUSTMENT` entry (append-only ledger).
@DriftAccessor(
  tables: [
    LocalAccounts,
    LocalTransactions,
    LocalReconciliationLogs,
    LocalCategories,
  ],
)
class ReconciliationDao extends DatabaseAccessor<AppDatabase>
    with _$ReconciliationDaoMixin {
  ReconciliationDao(super.db);

  static const Uuid _uuid = Uuid();

  /// Emits audit logs for [accountId], newest first.
  Stream<List<LocalReconciliationLog>> watchLogsByAccount(String accountId) {
    return (select(localReconciliationLogs)
          ..where((t) => t.accountId.equals(accountId))
          ..orderBy([(t) => OrderingTerm.desc(t.reconciledAt)]))
        .watch();
  }

  Future<List<LocalReconciliationLog>> getLogsByAccount(String accountId) {
    return (select(localReconciliationLogs)
          ..where((t) => t.accountId.equals(accountId))
          ..orderBy([(t) => OrderingTerm.desc(t.reconciledAt)]))
        .get();
  }

  /// Reconciles [accountId] to [physicalBalance] inside one SQLite transaction.
  ///
  /// When the variance is non-zero this inserts an adjustment transaction with
  /// `amount = |difference|`, sets the account balance to [physicalBalance], and
  /// enqueues both for sync. An audit log is always written, even on exact match.
  Future<ReconciliationOutcome> reconcileAccount({
    required String accountId,
    required BigInt physicalBalance,
    String notes = '',
    DateTime? now,
  }) {
    if (physicalBalance < BigInt.zero) {
      throw const ValidationException('Physical balance cannot be negative.');
    }

    return transaction<ReconciliationOutcome>(() async {
      final account = await (select(localAccounts)
            ..where((t) => t.id.equals(accountId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      if (account == null) {
        throw const DatabaseException(
          'Account not found or already deleted.',
          code: 'ACCOUNT_NOT_FOUND',
        );
      }

      final timestamp = (now ?? DateTime.now()).toUtc();
      final previousBalance = account.balance;
      final difference = physicalBalance - previousBalance;
      final trimmedNotes = notes.trim();

      String? adjustmentTxId;
      if (difference != BigInt.zero) {
        final systemCategoryId = await _ensureAdjustmentCategoryId(timestamp);
        adjustmentTxId = _uuid.v7();
        final absDifference = difference.abs();
        final label = difference.isNegative
            ? ReconciliationTransactionType.deficitNote
            : ReconciliationTransactionType.surplusNote;

        await into(localTransactions).insert(
          LocalTransactionsCompanion.insert(
            id: adjustmentTxId,
            accountId: accountId,
            categoryId: Value(systemCategoryId),
            amount: absDifference,
            currency: Value(account.currency),
            baseAmount: absDifference,
            type: ReconciliationTransactionType.adjustment,
            transactionTime: timestamp,
            note: Value(
              trimmedNotes.isEmpty ? label : '$label: $trimmedNotes',
            ),
            createdAt: timestamp,
            updatedAt: timestamp,
          ),
        );

        final insertedTx = await (select(localTransactions)
              ..where((t) => t.id.equals(adjustmentTxId!)))
            .getSingle();
        await db.outboxDao.enqueueTransactionMutation(
          transactionRecord: insertedTx,
          operation: OutboxOperation.create,
        );

        await (update(localAccounts)..where((t) => t.id.equals(accountId)))
            .write(
          LocalAccountsCompanion(
            balance: Value(physicalBalance),
            updatedAt: Value(timestamp),
            isSynced: const Value(false),
          ),
        );
        final updatedAccount = await (select(localAccounts)
              ..where((t) => t.id.equals(accountId)))
            .getSingle();
        await db.outboxDao.enqueueAccountMutation(
          account: updatedAccount,
          operation: OutboxOperation.update,
        );
      }

      final logId = _uuid.v7();
      await into(localReconciliationLogs).insert(
        LocalReconciliationLogsCompanion.insert(
          id: logId,
          accountId: accountId,
          adjustmentTransactionId: Value(adjustmentTxId),
          previousBalance: previousBalance,
          physicalBalance: physicalBalance,
          difference: difference,
          notes: Value(trimmedNotes),
          reconciledAt: timestamp,
          createdAt: timestamp,
        ),
      );

      return ReconciliationOutcome(
        accountId: accountId,
        previousBalance: previousBalance,
        physicalBalance: physicalBalance,
        difference: difference,
        logId: logId,
        reconciledAt: timestamp,
        adjustmentTransactionId: adjustmentTxId,
      );
    });
  }

  Future<String> _ensureAdjustmentCategoryId(DateTime timestamp) async {
    final existing = await (select(localCategories)
          ..where(
            (t) =>
                t.name.equals(ReconciliationTransactionType.systemCategoryName) &
                t.deletedAt.isNull(),
          )
          ..limit(1))
        .getSingleOrNull();
    if (existing != null) {
      return existing.id;
    }

    final categoryId = _uuid.v7();
    await into(localCategories).insert(
      LocalCategoriesCompanion.insert(
        id: categoryId,
        name: ReconciliationTransactionType.systemCategoryName,
        icon: 'balance',
        color: '#6C5E15',
        isWants: const Value(false),
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
    );

    final created = await (select(localCategories)
          ..where((t) => t.id.equals(categoryId)))
        .getSingle();
    await db.outboxDao.enqueueCategoryMutation(
      category: created,
      operation: OutboxOperation.create,
    );
    return categoryId;
  }
}
