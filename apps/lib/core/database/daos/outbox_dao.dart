import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/core/database/tables/outbox_mutations_table.dart';
import 'package:uuid/uuid.dart';

part 'outbox_dao.g.dart';

/// Supported entity types stored in [LocalOutboxMutations].
abstract final class OutboxEntityType {
  static const String account = 'ACCOUNT';
  static const String category = 'CATEGORY';
  static const String transaction = 'TRANSACTION';
  static const String vault = 'VAULT';
  static const String debt = 'DEBT';
  static const String budget = 'BUDGET';
}

/// Supported mutation operations stored in [LocalOutboxMutations].
abstract final class OutboxOperation {
  static const String create = 'CREATE';
  static const String update = 'UPDATE';
  static const String delete = 'DELETE';
}

/// Manages the local outbox mutation queue for deterministic offline-first sync.
@DriftAccessor(tables: [LocalOutboxMutations])
class OutboxDao extends DatabaseAccessor<AppDatabase> with _$OutboxDaoMixin {
  OutboxDao(super.db);

  static const Uuid _uuid = Uuid();

  /// Enqueues an offline mutation, coalescing pending records for the same entity.
  Future<void> enqueueMutation(LocalOutboxMutationsCompanion entry) {
    return transaction(() async {
      final entityType = entry.entityType.value;
      final entityId = entry.entityId.value;
      final incomingOp = entry.operation.value;

      final existing = await (select(localOutboxMutations)
            ..where(
              (t) =>
                  t.entityType.equals(entityType) &
                  t.entityId.equals(entityId),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
            ..limit(1))
          .getSingleOrNull();

      if (existing == null) {
        await into(localOutboxMutations).insert(entry);
        return;
      }

      // Preserve CREATE when an unsent newly-created entity is updated before first push,
      // and keep the original CREATE timestamp so parent entities stay ahead of child rows in FIFO.
      final coalescedOperation = existing.operation == OutboxOperation.create &&
              incomingOp == OutboxOperation.update
          ? OutboxOperation.create
          : incomingOp;
      final preservedCreatedAt = coalescedOperation == OutboxOperation.create
          ? existing.createdAt
          : entry.createdAt.value;

      await (update(localOutboxMutations)
            ..where((t) => t.id.equals(existing.id)))
          .write(
        LocalOutboxMutationsCompanion(
          operation: Value(coalescedOperation),
          payloadJson: entry.payloadJson,
          createdAt: Value(preservedCreatedAt),
          retryCount: const Value(0),
          lastError: const Value(null),
        ),
      );
    });
  }

  /// Convenience helper to enqueue a [LocalAccount] snapshot into the outbox.
  Future<void> enqueueAccountMutation({
    required LocalAccount account,
    required String operation,
  }) {
    final payload = jsonEncode(<String, Object?>{
      'id': account.id,
      'name': account.name,
      'type': account.type,
      'currency': account.currency,
      'balance_minor': account.balance.toString(),
      'created_at': account.createdAt.toUtc().toIso8601String(),
      'updated_at': account.updatedAt.toUtc().toIso8601String(),
      'deleted_at': account.deletedAt?.toUtc().toIso8601String(),
    });
    return enqueueMutation(
      LocalOutboxMutationsCompanion.insert(
        id: _uuid.v7(),
        entityType: OutboxEntityType.account,
        entityId: account.id,
        operation: operation,
        payloadJson: payload,
        createdAt: account.updatedAt.toUtc(),
      ),
    );
  }

  /// Convenience helper to enqueue a [LocalVault] snapshot into the outbox.
  Future<void> enqueueVaultMutation({
    required LocalVault vault,
    required String operation,
  }) {
    final payload = jsonEncode(<String, Object?>{
      'id': vault.id,
      'account_id': vault.accountId,
      'name': vault.name,
      'target_amount_minor': vault.targetAmount?.toString(),
      'current_balance_minor': vault.currentBalance.toString(),
      'target_date': vault.targetDate?.toUtc().toIso8601String(),
      'icon': vault.icon,
      'color_hex': vault.colorHex,
      'is_locked': vault.isLocked,
      'created_at': vault.createdAt.toUtc().toIso8601String(),
      'updated_at': vault.updatedAt.toUtc().toIso8601String(),
      'deleted_at': vault.deletedAt?.toUtc().toIso8601String(),
    });
    return enqueueMutation(
      LocalOutboxMutationsCompanion.insert(
        id: _uuid.v7(),
        entityType: OutboxEntityType.vault,
        entityId: vault.id,
        operation: operation,
        payloadJson: payload,
        createdAt: vault.updatedAt.toUtc(),
      ),
    );
  }

  /// Convenience helper to enqueue a [LocalCategory] snapshot into the outbox.
  Future<void> enqueueCategoryMutation({
    required LocalCategory category,
    required String operation,
  }) {
    final payload = jsonEncode(<String, Object?>{
      'id': category.id,
      'name': category.name,
      'icon': category.icon,
      'color': category.color,
      'is_wants': category.isWants,
      'created_at': category.createdAt.toUtc().toIso8601String(),
      'updated_at': category.updatedAt.toUtc().toIso8601String(),
      'deleted_at': category.deletedAt?.toUtc().toIso8601String(),
    });
    return enqueueMutation(
      LocalOutboxMutationsCompanion.insert(
        id: _uuid.v7(),
        entityType: OutboxEntityType.category,
        entityId: category.id,
        operation: operation,
        payloadJson: payload,
        createdAt: category.updatedAt.toUtc(),
      ),
    );
  }

  /// Convenience helper to enqueue a [LocalTransaction] snapshot into the outbox.
  Future<void> enqueueTransactionMutation({
    required LocalTransaction transactionRecord,
    required String operation,
  }) {
    final payload = jsonEncode(<String, Object?>{
      'id': transactionRecord.id,
      'account_id': transactionRecord.accountId,
      'destination_account_id': transactionRecord.destinationAccountId,
      'category_id': transactionRecord.categoryId,
      'type': transactionRecord.type,
      'amount_minor': transactionRecord.amount.toString(),
      'currency': transactionRecord.currency,
      'exchange_rate_to_base': transactionRecord.exchangeRateToBase.toString(),
      'base_amount_minor': transactionRecord.baseAmount.toString(),
      'is_talangan': transactionRecord.isTalangan,
      'transaction_date':
          transactionRecord.transactionTime.toUtc().toIso8601String(),
      'note': transactionRecord.note,
      'created_at': transactionRecord.createdAt.toUtc().toIso8601String(),
      'updated_at': transactionRecord.updatedAt.toUtc().toIso8601String(),
      'deleted_at': transactionRecord.deletedAt?.toUtc().toIso8601String(),
    });
    return enqueueMutation(
      LocalOutboxMutationsCompanion.insert(
        id: _uuid.v7(),
        entityType: OutboxEntityType.transaction,
        entityId: transactionRecord.id,
        operation: operation,
        payloadJson: payload,
        createdAt: transactionRecord.updatedAt.toUtc(),
      ),
    );
  }

  /// Convenience helper to enqueue a [LocalDebt] snapshot into the outbox.
  Future<void> enqueueDebtMutation({
    required LocalDebt debt,
    required String operation,
  }) {
    final payload = jsonEncode(<String, Object?>{
      'id': debt.id,
      'account_id': debt.accountId,
      'transaction_id': debt.transactionId,
      'person_name': debt.personName,
      'type': debt.type,
      'total_amount_minor': debt.totalAmount.toString(),
      'remaining_amount_minor': debt.remainingAmount.toString(),
      'due_date': debt.dueDate?.toUtc().toIso8601String(),
      'note': debt.note,
      'is_settled': debt.isSettled,
      'created_at': debt.createdAt.toUtc().toIso8601String(),
      'updated_at': debt.updatedAt.toUtc().toIso8601String(),
      'deleted_at': debt.deletedAt?.toUtc().toIso8601String(),
    });
    return enqueueMutation(
      LocalOutboxMutationsCompanion.insert(
        id: _uuid.v7(),
        entityType: OutboxEntityType.debt,
        entityId: debt.id,
        operation: operation,
        payloadJson: payload,
        createdAt: debt.updatedAt.toUtc(),
      ),
    );
  }

  /// Convenience helper to enqueue a [LocalBudget] snapshot into the outbox.
  Future<void> enqueueBudgetMutation({
    required LocalBudget budget,
    required String operation,
  }) {
    final payload = jsonEncode(<String, Object?>{
      'id': budget.id,
      'category_id': budget.categoryId,
      'period': budget.period,
      'allocated_amount_minor': budget.allocatedAmount.toString(),
      'spent_amount_minor': budget.spentAmount.toString(),
      'rollover_amount_minor': budget.rolloverAmount.toString(),
      'is_active': budget.isActive,
      'created_at': budget.createdAt.toUtc().toIso8601String(),
      'updated_at': budget.updatedAt.toUtc().toIso8601String(),
      'deleted_at': budget.deletedAt?.toUtc().toIso8601String(),
    });
    return enqueueMutation(
      LocalOutboxMutationsCompanion.insert(
        id: _uuid.v7(),
        entityType: OutboxEntityType.budget,
        entityId: budget.id,
        operation: operation,
        payloadJson: payload,
        createdAt: budget.updatedAt.toUtc(),
      ),
    );
  }

  /// Retrieves pending outbox mutations in chronological order (FIFO).
  Future<List<LocalOutboxMutation>> getPendingMutations({int limit = 50}) {
    return (select(localOutboxMutations)
          ..orderBy([
            (t) => OrderingTerm.asc(t.createdAt),
            (t) => OrderingTerm.asc(t.id),
          ])
          ..limit(limit))
        .get();
  }

  /// Emits a live stream of total unsynced outbox items for UI indicators.
  Stream<int> watchPendingCount() {
    final countExpr = localOutboxMutations.id.count();
    final query = selectOnly(localOutboxMutations)..addColumns([countExpr]);
    return query.watchSingle().map((row) => row.read(countExpr) ?? 0);
  }

  /// Removes acknowledged mutations from the outbox queue in a batch.
  Future<int> deleteMutations(List<String> ids) {
    if (ids.isEmpty) {
      return Future<int>.value(0);
    }
    return (delete(localOutboxMutations)..where((t) => t.id.isIn(ids))).go();
  }

  /// Atomically increments [retryCount] and stores the latest sync [error] message.
  Future<void> incrementRetry(String id, String error) async {
    await (update(localOutboxMutations)..where((t) => t.id.equals(id))).write(
      LocalOutboxMutationsCompanion.custom(
        retryCount: localOutboxMutations.retryCount + const Constant(1),
        lastError: Variable<String>(error),
      ),
    );
  }
}
