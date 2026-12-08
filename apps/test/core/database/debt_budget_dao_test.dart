import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/core/database/daos/debt_dao.dart';
import 'package:savoryx/core/database/daos/outbox_dao.dart';
import 'package:savoryx/core/error/exceptions.dart';
import 'package:savoryx/features/debt/data/datasources/debt_local_datasource.dart';
import 'package:savoryx/features/debt/data/repositories/debt_repository_impl.dart';
import 'package:savoryx/features/debt/domain/repositories/debt_repository.dart';
import 'package:savoryx/features/debt/domain/usecases/create_split_bill_usecase.dart';
import 'package:savoryx/features/debt/domain/usecases/revert_settlement_usecase.dart';
import 'package:savoryx/features/debt/domain/usecases/settle_debt_usecase.dart';
import 'package:uuid/uuid.dart';

void main() {
  group('DebtDao & BudgetDao In-Memory Drift Tests (Task #77)', () {
    late AppDatabase db;
    const uuid = Uuid();
    late String accountId;
    late String categoryId;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      final now = DateTime.now().toUtc();
      accountId = uuid.v7();
      categoryId = uuid.v7();

      await db.accountDao.insertAccount(
        LocalAccountsCompanion.insert(
          id: accountId,
          name: 'BCA Main',
          type: 'BANK',
          balance: Value(BigInt.from(1000000)),
          createdAt: now,
          updatedAt: now,
        ),
      );

      await db.categoryDao.insertCategory(
        LocalCategoriesCompanion.insert(
          id: categoryId,
          name: 'Dining Out',
          icon: 'restaurant',
          color: '#D90000',
          isWants: const Value(true),
          createdAt: now,
          updatedAt: now,
        ),
      );
    });

    tearDown(() async {
      await db.close();
    });

    group('DebtDao Tests', () {
      test('creates debts, orders by nearest dueDate, and filters by type', () async {
        final now = DateTime.now().toUtc();
        final laterDue = now.add(const Duration(days: 10));
        final soonerDue = now.add(const Duration(days: 2));

        await db.debtDao.createDebt(
          LocalDebtsCompanion.insert(
            id: uuid.v7(),
            personName: 'Budi',
            type: DebtRecordType.lent,
            totalAmount: BigInt.from(150000),
            remainingAmount: BigInt.from(150000),
            dueDate: Value(laterDue),
            createdAt: now,
            updatedAt: now,
          ),
        );

        await db.debtDao.createDebt(
          LocalDebtsCompanion.insert(
            id: uuid.v7(),
            personName: 'Ani',
            type: DebtRecordType.lent,
            totalAmount: BigInt.from(80000),
            remainingAmount: BigInt.from(80000),
            dueDate: Value(soonerDue),
            createdAt: now,
            updatedAt: now,
          ),
        );

        await db.debtDao.createDebt(
          LocalDebtsCompanion.insert(
            id: uuid.v7(),
            personName: 'Citra',
            type: DebtRecordType.borrowed,
            totalAmount: BigInt.from(50000),
            remainingAmount: BigInt.from(50000),
            createdAt: now,
            updatedAt: now,
          ),
        );

        final lentList =
            await db.debtDao.watchActiveDebts(type: DebtRecordType.lent).first;
        expect(lentList.length, equals(2));
        expect(lentList.first.personName, equals('Ani'));
        expect(lentList.last.personName, equals('Budi'));
      });

      test('partial and full settleDebt atomically updates debt, account balance, ledger, and outbox', () async {
        final now = DateTime.now().toUtc();
        final debtId = uuid.v7();

        await db.debtDao.createDebt(
          LocalDebtsCompanion.insert(
            id: debtId,
            personName: 'Dimas',
            type: DebtRecordType.lent,
            totalAmount: BigInt.from(200000),
            remainingAmount: BigInt.from(200000),
            createdAt: now,
            updatedAt: now,
          ),
        );

        // Partial settlement of 75,000
        final partial = await db.debtDao.settleDebt(
          debtId: debtId,
          accountId: accountId,
          amount: BigInt.from(75000),
        );
        expect(partial.debt.remainingAmount, equals(BigInt.from(125000)));
        expect(partial.debt.isSettled, isFalse);

        var acc = await db.accountDao.getAccountById(accountId);
        expect(acc!.balance, equals(BigInt.from(1075000)));

        // Full remaining settlement of 125,000
        final full = await db.debtDao.settleDebt(
          debtId: debtId,
          accountId: accountId,
        );
        expect(full.debt.remainingAmount, equals(BigInt.zero));
        expect(full.debt.isSettled, isTrue);

        acc = await db.accountDao.getAccountById(accountId);
        expect(acc!.balance, equals(BigInt.from(1200000)));

        final tx = await db.transactionDao
            .getTransactionById(full.settlementTransactionId);
        expect(tx, isNotNull);
        expect(tx!.type, equals('INCOME'));
        expect(tx.isTalangan, isTrue);

        final outbox = await db.outboxDao.getPendingMutations(limit: 50);
        expect(
          outbox.any((m) =>
              m.entityType == OutboxEntityType.debt && m.entityId == debtId),
          isTrue,
        );
      });

      test('borrowed settlement rejects insufficient account balance', () async {
        final now = DateTime.now().toUtc();
        final debtId = uuid.v7();

        await db.debtDao.createDebt(
          LocalDebtsCompanion.insert(
            id: debtId,
            personName: 'Eko',
            type: DebtRecordType.borrowed,
            totalAmount: BigInt.from(2500000),
            remainingAmount: BigInt.from(2500000),
            createdAt: now,
            updatedAt: now,
          ),
        );

        await expectLater(
          () => db.debtDao.settleDebt(
            debtId: debtId,
            accountId: accountId,
          ),
          throwsA(isA<ValidationException>()),
        );
      });

      test('createSplitBillTransaction atomically creates expense, debt, balance update, and outbox entries', () async {
        final outcome = await db.debtDao.createSplitBillTransaction(
          accountId: accountId,
          categoryId: categoryId,
          personName: 'Dina',
          personalShare: BigInt.from(75000),
          talanganAmount: BigInt.from(75000),
          note: 'Dinner at Ramen Bar',
        );

        expect(outcome.transactionRecord.amount, equals(BigInt.from(75000)));
        expect(outcome.transactionRecord.type, equals('EXPENSE'));
        expect(outcome.transactionRecord.isTalangan, isTrue);

        expect(outcome.debt.personName, equals('Dina'));
        expect(outcome.debt.type, equals(DebtRecordType.lent));
        expect(outcome.debt.totalAmount, equals(BigInt.from(75000)));
        expect(outcome.debt.remainingAmount, equals(BigInt.from(75000)));
        expect(outcome.debt.transactionId, equals(outcome.transactionRecord.id));

        // Initial balance 1,000,000 - (75,000 + 75,000) = 850,000
        expect(outcome.account.balance, equals(BigInt.from(850000)));

        final outbox = await db.outboxDao.getPendingMutations(limit: 50);
        expect(
          outbox.any((m) =>
              m.entityType == OutboxEntityType.transaction &&
              m.entityId == outcome.transactionRecord.id &&
              m.operation == OutboxOperation.create),
          isTrue,
        );
        expect(
          outbox.any((m) =>
              m.entityType == OutboxEntityType.account &&
              m.entityId == accountId &&
              m.payloadJson.contains('"balance_minor":"850000"')),
          isTrue,
        );
        expect(
          outbox.any((m) =>
              m.entityType == OutboxEntityType.debt &&
              m.entityId == outcome.debt.id &&
              m.operation == OutboxOperation.create),
          isTrue,
        );

        // Settling the created debt restores +75,000 back to 925,000 net (-75,000)
        final settled = await db.debtDao.settleDebt(
          debtId: outcome.debt.id,
          accountId: accountId,
        );
        expect(settled.debt.isSettled, isTrue);
        final accAfterSettle = await (db.select(db.localAccounts)
              ..where((t) => t.id.equals(accountId)))
            .getSingle();
        expect(accAfterSettle.balance, equals(BigInt.from(925000)));
      });

      test('CreateSplitBillUseCase -> DebtRepositoryImpl -> SQLite end-to-end persistence', () async {
        final repo = DebtRepositoryImpl(DebtLocalDataSourceImpl(db));
        final useCase = CreateSplitBillUseCase(repo);

        await useCase(
          SplitBillRequest(
            accountId: accountId,
            categoryId: categoryId,
            personName: 'Raka',
            personalShare: BigInt.from(40000),
            talanganAmount: BigInt.from(60000),
          ),
        );

        final debts = await db.debtDao.getActiveDebts();
        expect(debts.length, equals(1));
        expect(debts.first.personName, equals('Raka'));
        expect(debts.first.totalAmount, equals(BigInt.from(60000)));

        final acc = await db.accountDao.getAccountById(accountId);
        expect(acc!.balance, equals(BigInt.from(900000)));

        await expectLater(
          () => useCase(
            SplitBillRequest(
              accountId: accountId,
              personName: ' ',
              personalShare: BigInt.from(10000),
              talanganAmount: BigInt.from(10000),
            ),
          ),
          throwsArgumentError,
        );
      });

      test('SettleDebtUseCase and RevertSettlementUseCase round-trip atomically restores balances and tombstones tx', () async {
        final repo = DebtRepositoryImpl(DebtLocalDataSourceImpl(db));
        final settleUseCase = SettleDebtUseCase(repo);
        final revertUseCase = RevertSettlementUseCase(repo);
        final now = DateTime.now().toUtc();
        final debtId = uuid.v7();

        await db.debtDao.createDebt(
          LocalDebtsCompanion.insert(
            id: debtId,
            personName: 'Farhan',
            type: DebtRecordType.lent,
            totalAmount: BigInt.from(150000),
            remainingAmount: BigInt.from(150000),
            createdAt: now,
            updatedAt: now,
          ),
        );

        final receipt = await settleUseCase(
          debtId: debtId,
          accountId: accountId,
          amount: BigInt.from(150000),
        );
        expect(receipt.debt.isSettled, isTrue);
        expect(receipt.debt.remainingAmount, equals(BigInt.zero));

        var acc = await db.accountDao.getAccountById(accountId);
        expect(acc!.balance, equals(BigInt.from(1150000)));

        final reverted = await revertUseCase(receipt);
        expect(reverted.isSettled, isFalse);
        expect(reverted.remainingAmount, equals(BigInt.from(150000)));

        acc = await db.accountDao.getAccountById(accountId);
        expect(acc!.balance, equals(BigInt.from(1000000)));

        final settlementTx = await db.transactionDao
            .getTransactionById(receipt.settlementTransactionId);
        expect(settlementTx, isNotNull);
        expect(settlementTx?.deletedAt, isNotNull); // soft-deleted tombstone

        final outbox = await db.outboxDao.getPendingMutations(limit: 50);
        expect(
          outbox.any((m) =>
              m.entityType == OutboxEntityType.transaction &&
              m.entityId == receipt.settlementTransactionId &&
              m.operation == OutboxOperation.delete),
          isTrue,
        );
      });
    });

    group('BudgetDao Tests', () {
      test('upsertBudget creates and updates category period budget and tracks spent/rollover', () async {
        final now = DateTime.now().toUtc();
        final budgetId = uuid.v7();

        final created = await db.budgetDao.upsertBudget(
          LocalBudgetsCompanion.insert(
            id: budgetId,
            categoryId: categoryId,
            period: '2026-12',
            allocatedAmount: BigInt.from(1500000),
            createdAt: now,
            updatedAt: now,
          ),
        );
        expect(created.allocatedAmount, equals(BigInt.from(1500000)));
        expect(created.spentAmount, equals(BigInt.zero));

        // Update allocation for same period & category
        final updated = await db.budgetDao.upsertBudget(
          LocalBudgetsCompanion.insert(
            id: uuid.v7(),
            categoryId: categoryId,
            period: '2026-12',
            allocatedAmount: BigInt.from(1800000),
            createdAt: now,
            updatedAt: now,
          ),
        );
        expect(updated.id, equals(budgetId));
        expect(updated.allocatedAmount, equals(BigInt.from(1800000)));

        final withSpent = await db.budgetDao.addSpentAmount(
          period: '2026-12',
          categoryId: categoryId,
          delta: BigInt.from(350000),
        );
        expect(withSpent!.spentAmount, equals(BigInt.from(350000)));

        final withRollover = await db.budgetDao.updateRolloverAmount(
          budgetId: budgetId,
          rolloverAmount: BigInt.from(200000),
        );
        expect(withRollover.rolloverAmount, equals(BigInt.from(200000)));

        final periodBudgets =
            await db.budgetDao.watchBudgetByPeriod('2026-12').first;
        expect(periodBudgets.length, equals(1));
      });

      test('upsertBudget rejects malformed period strings', () async {
        final now = DateTime.now().toUtc();
        expect(
          () => db.budgetDao.upsertBudget(
            LocalBudgetsCompanion.insert(
              id: uuid.v7(),
              categoryId: categoryId,
              period: '2026-13',
              allocatedAmount: BigInt.from(500000),
              createdAt: now,
              updatedAt: now,
            ),
          ),
          throwsA(isA<ValidationException>()),
        );
      });
    });
  });
}
