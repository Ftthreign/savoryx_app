import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/core/database/daos/outbox_dao.dart';
import 'package:savoryx/core/database/daos/reconciliation_dao.dart';
import 'package:savoryx/core/error/exceptions.dart';
import 'package:savoryx/features/reconciliation/data/datasources/reconciliation_local_datasource.dart';
import 'package:savoryx/features/reconciliation/data/services/reconciliation_adjustment_pipeline.dart';
import 'package:uuid/uuid.dart';

void main() {
  group('ReconciliationLocalDataSource & Ledger Integrity Tests (Task #66)', () {
    late AppDatabase db;
    late ReconciliationLocalDataSource dataSource;
    const uuid = Uuid();
    late String accountId;
    late String categoryId;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      dataSource = ReconciliationLocalDataSourceImpl(db);

      final now = DateTime.now().toUtc();
      accountId = uuid.v7();
      categoryId = uuid.v7();

      await db.categoryDao.insertCategory(
        LocalCategoriesCompanion.insert(
          id: categoryId,
          name: 'Food & Drinks',
          icon: 'restaurant',
          color: '#D90000',
          isWants: const Value(false),
          createdAt: now,
          updatedAt: now,
        ),
      );

      await db.accountDao.insertAccount(
        LocalAccountsCompanion.insert(
          id: accountId,
          name: 'Main Wallet',
          type: 'CASH',
          balance: Value(BigInt.from(500000)),
          createdAt: now,
          updatedAt: now,
        ),
      );

      // Clear initial setup outbox entries to isolate reconciliation outbox assertions
      final existing = await db.outboxDao.getPendingMutations(limit: 50);
      await db.outboxDao.deleteMutations(existing.map((e) => e.id).toList());
    });

    tearDown(() async {
      await db.close();
    });

    test('surplus creates RECONCILIATION_ADJUSTMENT, preserves history, and enqueues outbox', () async {
      final pastTime = DateTime.now().toUtc().subtract(const Duration(days: 1));
      final histTxId = uuid.v7();

      await db.transactionDao.insertTransaction(
        LocalTransactionsCompanion.insert(
          id: histTxId,
          accountId: accountId,
          categoryId: Value(categoryId),
          amount: BigInt.from(25000),
          baseAmount: BigInt.from(25000),
          type: 'EXPENSE',
          transactionTime: pastTime,
          note: const Value('Morning coffee'),
          createdAt: pastTime,
          updatedAt: pastTime,
          isSynced: const Value(true),
        ),
      );

      final outcome = await dataSource.reconcile(
        accountId: accountId,
        physicalBalance: BigInt.from(575000),
        notes: 'Found cash in pocket',
      );

      expect(outcome.previousBalance, equals(BigInt.from(500000)));
      expect(outcome.physicalBalance, equals(BigInt.from(575000)));
      expect(outcome.difference, equals(BigInt.from(75000)));
      expect(outcome.hasAdjustment, isTrue);

      // 1. Historical transaction remains untouched
      final historical = await db.transactionDao.getTransactionById(histTxId);
      expect(historical, isNotNull);
      expect(historical!.amount, equals(BigInt.from(25000)));
      expect(historical.note, equals('Morning coffee'));
      expect(historical.deletedAt, isNull);

      // 2. Adjustment transaction appended with positive amount, surplus note, and system category
      final adjTx = await db.transactionDao.getTransactionById(
        outcome.adjustmentTransactionId!,
      );
      expect(adjTx, isNotNull);
      expect(adjTx!.type, equals(ReconciliationTransactionType.adjustment));
      expect(adjTx.amount, equals(BigInt.from(75000)));
      expect(adjTx.note, contains(ReconciliationTransactionType.surplusNote));
      expect(adjTx.categoryId, isNotNull);
      final adjCategory = await db.categoryDao.getCategoryById(adjTx.categoryId!);
      expect(adjCategory?.name, equals(ReconciliationTransactionType.systemCategoryName));

      // 3. Account balance updated to physical balance
      final updatedAccount = await db.accountDao.getAccountById(accountId);
      expect(updatedAccount!.balance, equals(BigInt.from(575000)));

      // 4. Audit log persisted
      final logs = await dataSource.getLogs(accountId);
      expect(logs.length, equals(1));
      expect(logs.first.difference, equals(BigInt.from(75000)));

      // 5. Outbox contains TRANSACTION (create) and ACCOUNT (update)
      final outbox = await db.outboxDao.getPendingMutations(limit: 50);
      expect(
        outbox.any((m) => m.entityType == OutboxEntityType.transaction && m.entityId == adjTx.id),
        isTrue,
      );
      expect(
        outbox.any((m) => m.entityType == OutboxEntityType.account && m.entityId == accountId),
        isTrue,
      );
    });

    test('deficit stores positive abs amount in ledger and negative signed difference in log', () async {
      final outcome = await dataSource.reconcile(
        accountId: accountId,
        physicalBalance: BigInt.from(420000),
        notes: 'Missing banknotes',
      );

      expect(outcome.difference, equals(BigInt.from(-80000)));
      expect(outcome.hasAdjustment, isTrue);

      final adjTx = await db.transactionDao.getTransactionById(
        outcome.adjustmentTransactionId!,
      );
      expect(adjTx, isNotNull);
      expect(adjTx!.amount, equals(BigInt.from(80000)));
      expect(adjTx.note, contains(ReconciliationTransactionType.deficitNote));

      final logs = await dataSource.getLogs(accountId);
      expect(logs.length, equals(1));
      expect(logs.first.difference, equals(BigInt.from(-80000)));
    });

    test('exact match records audit log without creating adjustment transaction or outbox entry', () async {
      final outcome = await dataSource.reconcile(
        accountId: accountId,
        physicalBalance: BigInt.from(500000),
        notes: 'Balanced audit',
      );

      expect(outcome.difference, equals(BigInt.zero));
      expect(outcome.hasAdjustment, isFalse);
      expect(outcome.adjustmentTransactionId, isNull);

      final logs = await dataSource.watchLogs(accountId).first;
      expect(logs.length, equals(1));
      expect(logs.first.adjustmentTransactionId, isNull);

      final outbox = await db.outboxDao.getPendingMutations(limit: 50);
      expect(outbox, isEmpty);
    });

    test('rejects negative physical balance and unknown account', () async {
      await expectLater(
        () => dataSource.reconcile(
          accountId: accountId,
          physicalBalance: BigInt.from(-1),
        ),
        throwsA(isA<ValidationException>()),
      );

      await expectLater(
        () => dataSource.reconcile(
          accountId: uuid.v7(),
          physicalBalance: BigInt.from(100000),
        ),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('ReconciliationAdjustmentPipeline flags over-allocated vaults after deficit', () async {
      final now = DateTime.now().toUtc();
      await db.vaultDao.createVault(
        LocalVaultsCompanion.insert(
          id: uuid.v7(),
          accountId: accountId,
          name: 'Tax Reserve',
          currentBalance: Value(BigInt.from(400000)),
          createdAt: now,
          updatedAt: now,
        ),
      );

      final pipeline = ReconciliationAdjustmentPipeline(dataSource, db);
      final result = await pipeline.execute(
        accountId: accountId,
        physicalBalance: BigInt.from(350000),
        notes: 'Deficit below vault total',
      );

      expect(result.outcome.difference, equals(BigInt.from(-150000)));
      expect(result.totalAllocatedVaults, equals(BigInt.from(400000)));
      expect(result.isOverAllocated, isTrue);
    });
  });
}
