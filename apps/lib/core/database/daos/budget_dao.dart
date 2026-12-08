import 'package:drift/drift.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/core/database/daos/outbox_dao.dart';
import 'package:savoryx/core/database/tables/budgets_table.dart';
import 'package:savoryx/core/database/tables/categories_table.dart';
import 'package:savoryx/core/error/exceptions.dart';

part 'budget_dao.g.dart';

@DriftAccessor(tables: [LocalBudgets, LocalCategories])
class BudgetDao extends DatabaseAccessor<AppDatabase> with _$BudgetDaoMixin {
  BudgetDao(super.db);

  static final RegExp _periodPattern = RegExp(r'^\d{4}-(0[1-9]|1[0-2])$');

  /// Emits active budgets for a given YYYY-MM [period].
  Stream<List<LocalBudget>> watchBudgetByPeriod(String period) {
    return (select(localBudgets)
          ..where(
            (t) =>
                t.period.equals(period) &
                t.isActive.equals(true) &
                t.deletedAt.isNull(),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .watch();
  }

  Future<List<LocalBudget>> getBudgetsByPeriod(String period) {
    return (select(localBudgets)
          ..where(
            (t) =>
                t.period.equals(period) &
                t.isActive.equals(true) &
                t.deletedAt.isNull(),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  Future<LocalBudget?> getBudgetByPeriodAndCategory({
    required String period,
    required String categoryId,
  }) {
    return (select(localBudgets)
          ..where(
            (t) =>
                t.period.equals(period) &
                t.categoryId.equals(categoryId) &
                t.deletedAt.isNull(),
          )
          ..limit(1))
        .getSingleOrNull();
  }

  /// Creates or updates a category budget for [period] and enqueues an outbox mutation.
  Future<LocalBudget> upsertBudget(LocalBudgetsCompanion companion) {
    final period = companion.period.value;
    if (!_periodPattern.hasMatch(period)) {
      throw ValidationException('Period must match YYYY-MM format: $period');
    }
    if (companion.allocatedAmount.value < BigInt.zero) {
      throw const ValidationException('Allocated budget cannot be negative.');
    }

    return transaction<LocalBudget>(() async {
      final categoryId = companion.categoryId.value;
      final category = await (select(localCategories)
            ..where((t) => t.id.equals(categoryId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      if (category == null) {
        throw const DatabaseException(
          'Parent category not found.',
          code: 'CATEGORY_NOT_FOUND',
        );
      }

      final existing = await getBudgetByPeriodAndCategory(
        period: period,
        categoryId: categoryId,
      );

      late final String targetId;
      late final String operation;

      if (existing == null) {
        await into(localBudgets).insert(companion);
        targetId = companion.id.value;
        operation = OutboxOperation.create;
      } else {
        targetId = existing.id;
        operation = OutboxOperation.update;
        await (update(localBudgets)..where((t) => t.id.equals(targetId))).write(
          LocalBudgetsCompanion(
            allocatedAmount: companion.allocatedAmount,
            spentAmount: companion.spentAmount.present
                ? companion.spentAmount
                : Value(existing.spentAmount),
            rolloverAmount: companion.rolloverAmount.present
                ? companion.rolloverAmount
                : Value(existing.rolloverAmount),
            isActive: companion.isActive.present
                ? companion.isActive
                : Value(existing.isActive),
            updatedAt: Value(DateTime.now().toUtc()),
            isSynced: const Value(false),
          ),
        );
      }

      final saved = await (select(localBudgets)
            ..where((t) => t.id.equals(targetId)))
          .getSingle();
      if (!saved.isSynced) {
        await db.outboxDao.enqueueBudgetMutation(
          budget: saved,
          operation: operation,
        );
      }
      return saved;
    });
  }

  /// Atomically adjusts spentAmount for an active category budget in [period].
  Future<LocalBudget?> addSpentAmount({
    required String period,
    required String categoryId,
    required BigInt delta,
  }) {
    return transaction<LocalBudget?>(() async {
      final existing = await getBudgetByPeriodAndCategory(
        period: period,
        categoryId: categoryId,
      );
      if (existing == null) return null;

      final nextSpent = existing.spentAmount + delta;
      final clampedSpent = nextSpent < BigInt.zero ? BigInt.zero : nextSpent;
      final now = DateTime.now().toUtc();

      await (update(localBudgets)..where((t) => t.id.equals(existing.id))).write(
        LocalBudgetsCompanion(
          spentAmount: Value(clampedSpent),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );

      final updated = await (select(localBudgets)
            ..where((t) => t.id.equals(existing.id)))
          .getSingle();
      await db.outboxDao.enqueueBudgetMutation(
        budget: updated,
        operation: OutboxOperation.update,
      );
      return updated;
    });
  }

  /// Updates the rolloverAmount carried into [budgetId] from the prior period.
  Future<LocalBudget> updateRolloverAmount({
    required String budgetId,
    required BigInt rolloverAmount,
  }) {
    return transaction<LocalBudget>(() async {
      final existing = await (select(localBudgets)
            ..where((t) => t.id.equals(budgetId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      if (existing == null) {
        throw const DatabaseException(
          'Budget record not found.',
          code: 'BUDGET_NOT_FOUND',
        );
      }

      await (update(localBudgets)..where((t) => t.id.equals(budgetId))).write(
        LocalBudgetsCompanion(
          rolloverAmount: Value(rolloverAmount),
          updatedAt: Value(DateTime.now().toUtc()),
          isSynced: const Value(false),
        ),
      );

      final updated = await (select(localBudgets)
            ..where((t) => t.id.equals(budgetId)))
          .getSingle();
      await db.outboxDao.enqueueBudgetMutation(
        budget: updated,
        operation: OutboxOperation.update,
      );
      return updated;
    });
  }
}
