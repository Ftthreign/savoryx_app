import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/core/database/daos/debt_dao.dart';
import 'package:savoryx/core/database/daos/outbox_dao.dart';
import 'package:savoryx/core/error/exceptions.dart';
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
