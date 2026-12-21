import 'dart:async';

import 'package:drift/drift.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/core/database/tables/categories_table.dart';
import 'package:savoryx/core/database/tables/cost_per_use_items_table.dart';
import 'package:savoryx/core/database/tables/regret_audits_table.dart';
import 'package:savoryx/core/database/tables/transactions_table.dart';
import 'package:savoryx/core/error/exceptions.dart';
import 'package:uuid/uuid.dart';

part 'behavioral_dao.g.dart';

/// Persisted verdicts for [LocalRegretAudits].
abstract final class RegretVerdictCode {
  static const String satisfied = 'SATISFIED';
  static const String neutral = 'NEUTRAL';
  static const String regret = 'REGRET';

  static bool isValid(String value) =>
      value == satisfied || value == neutral || value == regret;
}

/// Projection of a Wants expense transaction eligible for the 14-Day Regret Audit.
class DueRegretTransactionRow {
  const DueRegretTransactionRow({
    required this.transactionId,
    required this.amount,
    required this.currency,
    required this.categoryName,
    required this.note,
    required this.transactionTime,
  });

  final String transactionId;
  final BigInt amount;
  final String currency;
  final String categoryName;
  final String? note;
  final DateTime transactionTime;
}

@DriftAccessor(
  tables: [
    LocalCostPerUseItems,
    LocalRegretAudits,
    LocalTransactions,
    LocalCategories,
  ],
)
class BehavioralDao extends DatabaseAccessor<AppDatabase>
    with _$BehavioralDaoMixin {
  BehavioralDao(super.db);

  static const Uuid _uuid = Uuid();
  static const Duration regretCooldown = Duration(days: 14);

  /// Streams active Cost-per-Use items ordered by latest activity descending.
  Stream<List<LocalCostPerUseItem>> watchActiveCostPerUseItems() {
    return (select(localCostPerUseItems)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  Future<LocalCostPerUseItem?> getCostPerUseItemById(String id) {
    return (select(localCostPerUseItems)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  /// Inserts a new Cost-per-Use item with UUIDv7.
  Future<LocalCostPerUseItem> insertCostPerUseItem({
    required String itemName,
    required BigInt purchasePrice,
    required DateTime purchasedAt,
    String? transactionId,
    int initialUsageCount = 1,
    String? id,
    DateTime? nowOverride,
  }) {
    final trimmedName = itemName.trim();
    if (trimmedName.isEmpty) {
      throw const ValidationException('Nama barang tidak boleh kosong.');
    }
    if (purchasePrice <= BigInt.zero) {
      throw const ValidationException('Harga barang harus lebih dari nol.');
    }
    final safeUsage = initialUsageCount > 0 ? initialUsageCount : 1;
    final now = (nowOverride ?? DateTime.now()).toUtc();
    final itemId = id ?? _uuid.v7();

    return transaction<LocalCostPerUseItem>(() async {
      await into(localCostPerUseItems).insert(
        LocalCostPerUseItemsCompanion.insert(
          id: itemId,
          transactionId: Value(transactionId),
          itemName: trimmedName,
          purchasePrice: purchasePrice,
          usageCount: Value(safeUsage),
          purchasedAt: purchasedAt.toUtc(),
          createdAt: now,
          updatedAt: now,
        ),
      );
      return (select(localCostPerUseItems)..where((t) => t.id.equals(itemId)))
          .getSingle();
    });
  }

  /// Atomically increments `usageCount` by 1 for [itemId].
  Future<LocalCostPerUseItem> incrementUsageCount(
    String itemId, {
    DateTime? nowOverride,
  }) {
    return transaction<LocalCostPerUseItem>(() async {
      final existing = await (select(localCostPerUseItems)
            ..where((t) => t.id.equals(itemId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      if (existing == null) {
        throw const DatabaseException(
          'Item Cost-per-Use tidak ditemukan.',
          code: 'ITEM_NOT_FOUND',
        );
      }

      final now = (nowOverride ?? DateTime.now()).toUtc();
      await (update(localCostPerUseItems)..where((t) => t.id.equals(itemId)))
          .write(
        LocalCostPerUseItemsCompanion(
          usageCount: Value(existing.usageCount + 1),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
      return (select(localCostPerUseItems)..where((t) => t.id.equals(itemId)))
          .getSingle();
    });
  }

  /// Soft-deletes a Cost-per-Use item using tombstone `deletedAt`.
  Future<void> softDeleteCostPerUseItem(
    String itemId, {
    DateTime? nowOverride,
  }) async {
    final now = (nowOverride ?? DateTime.now()).toUtc();
    await (update(localCostPerUseItems)..where((t) => t.id.equals(itemId)))
        .write(
      LocalCostPerUseItemsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }

  /// Queries active `EXPENSE` transactions in `isWants == true` categories that are
  /// at least 14 days old and have not yet been audited in [LocalRegretAudits].
  Future<List<DueRegretTransactionRow>> getDueRegretTransactions({
    DateTime? referenceUtc,
  }) async {
    final DateTime cutoff =
        (referenceUtc ?? DateTime.now()).toUtc().subtract(regretCooldown);

    final (transactions, categories, audits) = await (
      (select(localTransactions)
            ..where(
              (t) =>
                  t.deletedAt.isNull() &
                  t.type.equals('EXPENSE') &
                  t.transactionTime.isSmallerOrEqualValue(cutoff),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.transactionTime)]))
          .get(),
      (select(localCategories)
            ..where((c) => c.deletedAt.isNull() & c.isWants.equals(true)))
          .get(),
      (select(localRegretAudits)..where((a) => a.deletedAt.isNull())).get(),
    ).wait;

    final Map<String, LocalCategory> wantsById = <String, LocalCategory>{
      for (final cat in categories) cat.id: cat,
    };
    final Set<String> auditedTxIds = <String>{
      for (final audit in audits) audit.transactionId,
    };

    final List<DueRegretTransactionRow> due = <DueRegretTransactionRow>[];
    for (final tx in transactions) {
      final String? catId = tx.categoryId;
      if (catId == null) {
        continue;
      }
      final LocalCategory? wantsCat = wantsById[catId];
      if (wantsCat == null || auditedTxIds.contains(tx.id)) {
        continue;
      }
      due.add(
        DueRegretTransactionRow(
          transactionId: tx.id,
          amount: tx.baseAmount > BigInt.zero ? tx.baseAmount : tx.amount,
          currency: tx.currency,
          categoryName: wantsCat.name,
          note: tx.note,
          transactionTime: tx.transactionTime,
        ),
      );
    }
    return due;
  }

  /// Reactively watches pending 14-Day Regret Audit items using cancel-safe Drift trigger.
  Stream<List<DueRegretTransactionRow>> watchDueRegretTransactions({
    DateTime? referenceUtc,
  }) {
    return Stream<List<DueRegretTransactionRow>>.multi(
      (MultiStreamController<List<DueRegretTransactionRow>> controller) {
        bool isClosed = false;

        Future<void> pushLatest() async {
          if (isClosed) {
            return;
          }
          try {
            final rows = await getDueRegretTransactions(
              referenceUtc: referenceUtc,
            );
            if (!isClosed) {
              controller.add(rows);
            }
          } catch (e, st) {
            if (!isClosed) {
              controller.addError(e, st);
            }
          }
        }

        final sub = customSelect(
          'SELECT 1',
          readsFrom: <ResultSetImplementation<HasResultSet, Object?>>{
            localTransactions,
            localCategories,
            localRegretAudits,
          },
        ).watch().listen((_) => unawaited(pushLatest()));

        controller.onCancel = () {
          isClosed = true;
          return sub.cancel();
        };
      },
    );
  }

  /// Streams completed regret audits ordered newest first.
  Stream<List<LocalRegretAudit>> watchCompletedRegretAudits() {
    return (select(localRegretAudits)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.auditedAt)]))
        .watch();
  }

  /// Records a 14-Day Regret Audit verdict for [transactionId].
  Future<LocalRegretAudit> submitRegretVerdict({
    required String transactionId,
    required String verdict,
    String? reflectionNote,
    DateTime? nowOverride,
  }) {
    final String normalizedVerdict = verdict.trim().toUpperCase();
    if (!RegretVerdictCode.isValid(normalizedVerdict)) {
      throw ValidationException('Verdict audit tidak valid: $verdict');
    }

    return transaction<LocalRegretAudit>(() async {
      final now = (nowOverride ?? DateTime.now()).toUtc();
      final existing = await (select(localRegretAudits)
            ..where((t) => t.transactionId.equals(transactionId)))
          .getSingleOrNull();

      final String targetId;
      if (existing == null) {
        targetId = _uuid.v7();
        await into(localRegretAudits).insert(
          LocalRegretAuditsCompanion.insert(
            id: targetId,
            transactionId: transactionId,
            verdict: normalizedVerdict,
            reflectionNote: Value(reflectionNote?.trim()),
            auditedAt: now,
            createdAt: now,
            updatedAt: now,
          ),
        );
      } else {
        targetId = existing.id;
        await (update(localRegretAudits)..where((t) => t.id.equals(targetId)))
            .write(
          LocalRegretAuditsCompanion(
            verdict: Value(normalizedVerdict),
            reflectionNote: Value(reflectionNote?.trim()),
            auditedAt: Value(now),
            updatedAt: Value(now),
            deletedAt: const Value(null),
            isSynced: const Value(false),
          ),
        );
      }

      return (select(localRegretAudits)..where((t) => t.id.equals(targetId)))
          .getSingle();
    });
  }
}
