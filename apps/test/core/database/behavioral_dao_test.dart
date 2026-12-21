import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/core/database/daos/behavioral_dao.dart';
import 'package:uuid/uuid.dart';

void main() {
  group('BehavioralDao & Drift v7 Migration Tests (Task #111)', () {
    late AppDatabase db;
    const uuid = Uuid();
    late String accountId;
    late String wantsCatId;
    late String needsCatId;

    setUp(() async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      db = AppDatabase.forTesting(NativeDatabase.memory());
      final accounts = await db.accountDao.getAllActiveAccounts();
      accountId = accounts.first.id;

      final cats = await db.categoryDao.getAllActiveCategories();
      wantsCatId = cats.firstWhere((c) => c.isWants).id;
      needsCatId = cats.firstWhere((c) => !c.isWants).id;
    });

    tearDown(() async {
      await db.close();
    });

    test('upgrades cleanly from Drift schemaVersion 6 to 7 creating behavioral tables',
        () async {
      final migratedDb = AppDatabase.forTesting(
        NativeDatabase.memory(
          setup: (rawDb) {
            rawDb.execute('''
              CREATE TABLE local_accounts (
                id TEXT NOT NULL PRIMARY KEY, name TEXT NOT NULL, type TEXT NOT NULL,
                balance INTEGER NOT NULL, currency TEXT NOT NULL DEFAULT 'IDR',
                created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL,
                deleted_at INTEGER NULL, is_synced INTEGER NOT NULL DEFAULT 0
              );
              CREATE TABLE local_categories (
                id TEXT NOT NULL PRIMARY KEY, name TEXT NOT NULL, icon TEXT NOT NULL,
                color TEXT NOT NULL, is_wants INTEGER NOT NULL DEFAULT 0,
                created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL,
                deleted_at INTEGER NULL, is_synced INTEGER NOT NULL DEFAULT 0
              );
              CREATE TABLE local_transactions (
                id TEXT NOT NULL PRIMARY KEY, account_id TEXT NOT NULL,
                destination_account_id TEXT NULL, category_id TEXT NULL,
                amount INTEGER NOT NULL, currency TEXT NOT NULL DEFAULT 'IDR',
                exchange_rate_to_base INTEGER NOT NULL DEFAULT 1000000,
                base_amount INTEGER NOT NULL, type TEXT NOT NULL,
                transaction_time INTEGER NOT NULL, note TEXT NULL,
                is_talangan INTEGER NOT NULL DEFAULT 0,
                created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL,
                deleted_at INTEGER NULL, is_synced INTEGER NOT NULL DEFAULT 0
              );
              PRAGMA user_version = 6;
            ''');
          },
        ),
      );
      addTearDown(migratedDb.close);

      final tables = await migratedDb
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name IN ('local_cost_per_use_items', 'local_regret_audits')",
          )
          .get();
      expect(tables, hasLength(2));
      expect(migratedDb.schemaVersion, equals(7));
    });

    test('inserts, increments usage, and soft-deletes Cost-per-Use items',
        () async {
      final now = DateTime.utc(2026, 12, 21);
      final created = await db.behavioralDao.insertCostPerUseItem(
        itemName: 'Sepatu Lari',
        purchasePrice: BigInt.from(1200000),
        purchasedAt: now.subtract(const Duration(days: 10)),
        nowOverride: now,
      );
      expect(created.usageCount, equals(1));

      final incremented = await db.behavioralDao.incrementUsageCount(created.id);
      expect(incremented.usageCount, equals(2));

      await db.behavioralDao.softDeleteCostPerUseItem(created.id);
      final active = await db.behavioralDao.watchActiveCostPerUseItems().first;
      expect(active, isEmpty);
    });

    test(
        'triggers 14-Day Regret Audit ONLY for Wants expenses >= 14 days old and removes after verdict',
        () async {
      final refNow = DateTime.utc(2026, 12, 21, 12, 0);
      final eligibleWantsId = uuid.v7();
      final tooRecentWantsId = uuid.v7();
      final oldNeedsId = uuid.v7();

      await db.transactionDao.insertTransaction(
        LocalTransactionsCompanion.insert(
          id: eligibleWantsId,
          accountId: accountId,
          categoryId: Value(wantsCatId),
          amount: BigInt.from(350000),
          baseAmount: BigInt.from(350000),
          type: 'EXPENSE',
          transactionTime: refNow.subtract(const Duration(days: 15)),
          note: const Value('Headset Bluetooth'),
          createdAt: refNow,
          updatedAt: refNow,
          isSynced: const Value(true),
        ),
      );

      await db.transactionDao.insertTransaction(
        LocalTransactionsCompanion.insert(
          id: tooRecentWantsId,
          accountId: accountId,
          categoryId: Value(wantsCatId),
          amount: BigInt.from(75000),
          baseAmount: BigInt.from(75000),
          type: 'EXPENSE',
          transactionTime: refNow.subtract(const Duration(days: 5)),
          note: const Value('Kopi Kekinian'),
          createdAt: refNow,
          updatedAt: refNow,
          isSynced: const Value(true),
        ),
      );

      await db.transactionDao.insertTransaction(
        LocalTransactionsCompanion.insert(
          id: oldNeedsId,
          accountId: accountId,
          categoryId: Value(needsCatId),
          amount: BigInt.from(200000),
          baseAmount: BigInt.from(200000),
          type: 'EXPENSE',
          transactionTime: refNow.subtract(const Duration(days: 20)),
          note: const Value('Beras Bulanan'),
          createdAt: refNow,
          updatedAt: refNow,
          isSynced: const Value(true),
        ),
      );

      final dueBefore = await db.behavioralDao.getDueRegretTransactions(
        referenceUtc: refNow,
      );
      expect(dueBefore, hasLength(1));
      expect(dueBefore.first.transactionId, equals(eligibleWantsId));

      await db.behavioralDao.submitRegretVerdict(
        transactionId: eligibleWantsId,
        verdict: RegretVerdictCode.satisfied,
        reflectionNote: 'Dipakai kerja setiap hari',
        nowOverride: refNow,
      );

      final dueAfter = await db.behavioralDao.getDueRegretTransactions(
        referenceUtc: refNow,
      );
      expect(dueAfter, isEmpty);
    });
  });
}
