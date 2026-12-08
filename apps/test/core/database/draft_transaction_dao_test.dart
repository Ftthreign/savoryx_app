import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/core/database/daos/draft_transaction_dao.dart';
import 'package:savoryx/core/database/daos/outbox_dao.dart';
import 'package:savoryx/core/error/exceptions.dart';
import 'package:savoryx/core/utils/bank_regex_parser.dart';
import 'package:savoryx/features/notification_parser/data/repositories/draft_transaction_repository_impl.dart';
import 'package:savoryx/features/notification_parser/domain/usecases/approve_draft_transaction_usecase.dart';
import 'package:savoryx/features/notification_parser/domain/usecases/dismiss_draft_transaction_usecase.dart';
import 'package:savoryx/features/notification_parser/domain/usecases/save_parsed_draft_usecase.dart';
import 'package:uuid/uuid.dart';

void main() {
  group('DraftTransactionDao & Drift v6 Migration Tests (Task #99)', () {
    late AppDatabase db;
    const uuid = Uuid();
    late String accountId;
    late String coffeeCatId;
    late String billCatId;

    setUp(() async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      db = AppDatabase.forTesting(NativeDatabase.memory());
      final now = DateTime.now().toUtc();
      accountId = uuid.v7();

      await db.accountDao.insertAccount(
        LocalAccountsCompanion.insert(
          id: accountId,
          name: 'Rekening Test BCA',
          type: 'BANK',
          balance: Value(BigInt.from(500000)),
          createdAt: now,
          updatedAt: now,
          isSynced: const Value(true),
        ),
      );

      final seededCats = await db.categoryDao.getAllActiveCategories();
      coffeeCatId = seededCats
          .firstWhere((c) => c.name == 'Ngopi & Kafe')
          .id;
      billCatId = seededCats
          .firstWhere((c) => c.name == 'Tagihan & Utilitas')
          .id;
    });

    tearDown(() async {
      await db.close();
    });

    test('upgrades cleanly from Drift schemaVersion 5 to 6 creating local_draft_transactions',
        () async {
      final migratedDb = AppDatabase.forTesting(
        NativeDatabase.memory(
          setup: (rawDb) {
            rawDb.execute('''
              CREATE TABLE local_accounts (
                id TEXT NOT NULL PRIMARY KEY,
                name TEXT NOT NULL,
                type TEXT NOT NULL,
                balance INTEGER NOT NULL,
                currency TEXT NOT NULL DEFAULT 'IDR',
                created_at INTEGER NOT NULL,
                updated_at INTEGER NOT NULL,
                deleted_at INTEGER NULL,
                is_synced INTEGER NOT NULL DEFAULT 0
              );
              CREATE TABLE local_categories (
                id TEXT NOT NULL PRIMARY KEY,
                name TEXT NOT NULL,
                icon TEXT NOT NULL,
                color TEXT NOT NULL,
                is_wants INTEGER NOT NULL DEFAULT 0,
                created_at INTEGER NOT NULL,
                updated_at INTEGER NOT NULL,
                deleted_at INTEGER NULL,
                is_synced INTEGER NOT NULL DEFAULT 0
              );
              CREATE TABLE local_transactions (
                id TEXT NOT NULL PRIMARY KEY,
                account_id TEXT NOT NULL,
                destination_account_id TEXT NULL,
                category_id TEXT NULL,
                amount INTEGER NOT NULL,
                currency TEXT NOT NULL DEFAULT 'IDR',
                exchange_rate_to_base INTEGER NOT NULL DEFAULT 1000000,
                base_amount INTEGER NOT NULL,
                type TEXT NOT NULL,
                transaction_time INTEGER NOT NULL,
                note TEXT NULL,
                is_talangan INTEGER NOT NULL DEFAULT 0,
                created_at INTEGER NOT NULL,
                updated_at INTEGER NOT NULL,
                deleted_at INTEGER NULL,
                is_synced INTEGER NOT NULL DEFAULT 0
              );
              CREATE TABLE local_outbox_mutations (
                id TEXT NOT NULL PRIMARY KEY,
                entity_type TEXT NOT NULL,
                entity_id TEXT NOT NULL,
                operation TEXT NOT NULL,
                payload_json TEXT NOT NULL,
                created_at INTEGER NOT NULL,
                retry_count INTEGER NOT NULL DEFAULT 0,
                last_error TEXT NULL
              );
              PRAGMA user_version = 5;
            ''');
          },
        ),
      );

      addTearDown(migratedDb.close);

      final tables = await migratedDb
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='local_draft_transactions'",
          )
          .get();
      expect(tables, hasLength(1));
      expect(migratedDb.schemaVersion, equals(6));
    });

    test('deduplicates identical drafts within 5 seconds and allows after 6 seconds',
        () async {
      final t0 = DateTime.utc(2026, 12, 8, 14, 0, 0);

      final first = await db.draftTransactionDao.insertDraftWithDedupe(
        amount: BigInt.from(25000),
        merchant: 'Kopi Kenangan',
        sourceBank: 'BCA',
        sourcePackage: 'com.bca',
        transactionType: 'EXPENSE',
        rawText: 'Pembayaran QRIS sebesar Rp25.000 di Kopi Kenangan',
        occurredAt: t0,
        createdAtOverride: t0,
      );
      expect(first, isNotNull);

      final duplicateWithin3s =
          await db.draftTransactionDao.insertDraftWithDedupe(
        amount: BigInt.from(25000),
        merchant: 'Kopi Kenangan',
        sourceBank: 'BCA',
        sourcePackage: 'com.bca',
        transactionType: 'EXPENSE',
        rawText: 'Pembayaran QRIS sebesar Rp25.000 di Kopi Kenangan',
        occurredAt: t0.add(const Duration(seconds: 3)),
        createdAtOverride: t0.add(const Duration(seconds: 3)),
      );
      expect(duplicateWithin3s, isNull);

      final allowedAfter6s = await db.draftTransactionDao.insertDraftWithDedupe(
        amount: BigInt.from(25000),
        merchant: 'Kopi Kenangan',
        sourceBank: 'BCA',
        sourcePackage: 'com.bca',
        transactionType: 'EXPENSE',
        rawText: 'Pembayaran QRIS sebesar Rp25.000 di Kopi Kenangan',
        occurredAt: t0.add(const Duration(seconds: 6)),
        createdAtOverride: t0.add(const Duration(seconds: 6)),
      );
      expect(allowedAfter6s, isNotNull);

      final pending = await db.draftTransactionDao.getPendingDrafts();
      expect(pending, hasLength(2));
    });

    test('auto-categorizes merchant keywords offline against LocalCategories',
        () async {
      final now = DateTime.utc(2026, 12, 8, 14, 5, 0);

      final coffeeDraft = await db.draftTransactionDao.insertDraftWithDedupe(
        amount: BigInt.from(32000),
        merchant: 'STARBUCKS SUDIRMAN',
        sourceBank: 'Mandiri Livin',
        sourcePackage: 'id.bmri.livin',
        transactionType: 'EXPENSE',
        rawText: 'Berhasil bayar QRIS Rp 32.000 di STARBUCKS SUDIRMAN',
        occurredAt: now,
        createdAtOverride: now,
      );
      expect(coffeeDraft?.suggestedCategoryId, equals(coffeeCatId));

      final plnDraft = await db.draftTransactionDao.insertDraftWithDedupe(
        amount: BigInt.from(150000),
        merchant: 'PLN TOKEN PRABAYAR',
        sourceBank: 'BRImo',
        sourcePackage: 'id.co.bri.brimo',
        transactionType: 'EXPENSE',
        rawText: 'Pembayaran QRIS Rp150.000 di PLN TOKEN PRABAYAR berhasil',
        occurredAt: now.add(const Duration(seconds: 1)),
        createdAtOverride: now.add(const Duration(seconds: 1)),
      );
      expect(plnDraft?.suggestedCategoryId, equals(billCatId));
    });

    test(
        'quick approve atomically creates transaction, deducts balance, updates budget, queues outbox WITHOUT rawText',
        () async {
      final now = DateTime.utc(2026, 12, 8, 14, 10, 0);
      const rawNotification =
          'Pembayaran QRIS sebesar Rp45.000 di Fore Coffee Senopati RAHASIA-RAW';

      await db.budgetDao.upsertBudget(
        LocalBudgetsCompanion.insert(
          id: uuid.v7(),
          categoryId: coffeeCatId,
          period: '2026-12',
          allocatedAmount: BigInt.from(300000),
          createdAt: now,
          updatedAt: now,
          isSynced: const Value(true),
        ),
      );

      final draft = await db.draftTransactionDao.insertDraftWithDedupe(
        amount: BigInt.from(45000),
        merchant: 'Fore Coffee Senopati',
        sourceBank: 'BCA',
        sourcePackage: 'com.bca',
        transactionType: 'EXPENSE',
        rawText: rawNotification,
        occurredAt: now,
        createdAtOverride: now,
      );
      expect(draft, isNotNull);

      // No outbox row should ever be created for a pending draft.
      final outboxBefore = await db.select(db.localOutboxMutations).get();
      expect(outboxBefore, isEmpty);

      final outcome = await db.draftTransactionDao.approveDraftAtomically(
        draftId: draft!.id,
        accountId: accountId,
        nowOverride: now.add(const Duration(seconds: 2)),
      );

      expect(outcome.draft.status, equals(DraftTransactionStatus.approved));
      expect(outcome.account.balance, equals(BigInt.from(455000)));
      expect(outcome.transactionRecord.amount, equals(BigInt.from(45000)));
      expect(outcome.transactionRecord.categoryId, equals(coffeeCatId));
      expect(
        outcome.transactionRecord.note,
        equals('BCA: Fore Coffee Senopati'),
      );
      expect(
        outcome.transactionRecord.note!.contains('RAHASIA-RAW'),
        isFalse,
      );

      final updatedBudget = await db.budgetDao.getBudgetByPeriodAndCategory(
        period: '2026-12',
        categoryId: coffeeCatId,
      );
      expect(updatedBudget?.spentAmount, equals(BigInt.from(45000)));

      final outboxAfter = await db.select(db.localOutboxMutations).get();
      expect(
        outboxAfter.map((e) => e.entityType).toSet(),
        containsAll(<String>[
          OutboxEntityType.account,
          OutboxEntityType.transaction,
          OutboxEntityType.budget,
        ]),
      );
      for (final row in outboxAfter) {
        expect(row.payloadJson.contains('RAHASIA-RAW'), isFalse);
      }

      // Approving an already approved draft must fail validation cleanly.
      await expectLater(
        () => db.draftTransactionDao.approveDraftAtomically(
          draftId: draft.id,
          accountId: accountId,
        ),
        throwsA(isA<ValidationException>()),
      );
    });

    test('quick approve INCOME credits account balance & repository usecases work end-to-end',
        () async {
      final repo = DraftTransactionRepositoryImpl(db);
      final saveUseCase = SaveParsedDraftUseCase(repo);
      final approveUseCase = ApproveDraftTransactionUseCase(repo);
      final dismissUseCase = DismissDraftTransactionUseCase(repo);

      final now = DateTime.utc(2026, 12, 8, 15, 0, 0);
      final incomeDraft = await saveUseCase(
        ParsedBankNotification(
          amountMinorUnits: 120000,
          merchantName: 'Transfer Masuk Gaji',
          transactionType: ParsedBankTxType.income,
          sourceBankLabel: 'BCA',
          sourcePackage: 'com.bca',
          occurredAt: now,
          rawText: 'Uang masuk Rp 120.000 dari Kantor',
        ),
      );
      expect(incomeDraft, isNotNull);

      final txId = await approveUseCase(
        draftId: incomeDraft!.id,
        accountId: accountId,
      );
      expect(txId, isNotEmpty);

      final accountAfterIncome = await db.accountDao.getAccountById(accountId);
      expect(accountAfterIncome?.balance, equals(BigInt.from(620000)));

      final extraDraft = await saveUseCase(
        ParsedBankNotification(
          amountMinorUnits: 15000,
          merchantName: 'Parkir Mall',
          transactionType: ParsedBankTxType.expense,
          sourceBankLabel: 'GoPay',
          sourcePackage: 'com.gojek.app',
          occurredAt: now.add(const Duration(seconds: 10)),
          rawText: 'Bayar GoPay Rp15.000 di Parkir Mall',
        ),
      );
      expect(extraDraft, isNotNull);
      await dismissUseCase(extraDraft!.id);

      final remainingPending = await db.draftTransactionDao.getPendingDrafts();
      expect(remainingPending, isEmpty);

      final accountAfterDismiss = await db.accountDao.getAccountById(accountId);
      expect(accountAfterDismiss?.balance, equals(BigInt.from(620000)));
    });
  });
}
