import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/features/backup/data/datasources/local_db_dump_datasource.dart';
import 'package:savoryx/features/backup/data/datasources/local_db_restore_datasource.dart';

void main() {
  late AppDatabase db;
  late LocalDbDumpDataSource dumpDataSource;
  late LocalDbRestoreDataSource restoreDataSource;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dumpDataSource = LocalDbDumpDataSource(
      database: db,
      clock: () => DateTime.utc(2026, 12, 21, 9, 0, 0),
    );
    restoreDataSource = LocalDbRestoreDataSource(database: db);
    // Initialize schema & seeds
    await db.select(db.localAccounts).get();
  });

  tearDown(() async {
    await db.close();
  });

  group('LocalDbRestoreDataSource (Task #137)', () {
    test('performs full atomic round-trip dump -> wipe -> restore cleanly',
        () async {
      final now = DateTime.utc(2026, 12, 21, 8, 30, 0);
      final accounts = await db.select(db.localAccounts).get();
      final categories = await db.select(db.localCategories).get();
      final accountId = accounts.first.id;
      final categoryId = categories.first.id;

      await db.into(db.localTransactions).insert(
            LocalTransactionsCompanion.insert(
              id: 'tx-restore-1',
              accountId: accountId,
              categoryId: Value<String?>(categoryId),
              amount: BigInt.from(275000),
              baseAmount: BigInt.from(275000),
              type: 'EXPENSE',
              transactionTime: now,
              note: const Value<String?>('Belanja bulanan supermarket'),
              createdAt: now,
              updatedAt: now,
            ),
          );

      final dump = await dumpDataSource.extractDump();

      // Mutate/wipe database to simulate fresh install or overwritten state
      await db.delete(db.localTransactions).go();
      expect(await db.select(db.localTransactions).get(), isEmpty);

      final restored = await restoreDataSource.restoreFromJson(dump.jsonPayload);
      expect(restored.schemaVersion, equals(7));
      expect(restored.restoredTableCounts['local_transactions'], equals(1));

      final restoredTxs = await db.select(db.localTransactions).get();
      expect(restoredTxs.length, equals(1));
      expect(restoredTxs.first.id, equals('tx-restore-1'));
      expect(restoredTxs.first.amount, equals(BigInt.from(275000)));
    });

    test('rejects newer backup schema_version without mutating existing data',
        () async {
      final initialAccounts = await db.select(db.localAccounts).get();
      final futurePayload = jsonEncode(<String, Object?>{
        'metadata': <String, Object?>{
          'format_version': 1,
          'schema_version': 99,
          'exported_at_utc': '2026-12-21T09:00:00.000Z',
        },
        'tables': <String, Object?>{},
      });

      await expectLater(
        () => restoreDataSource.restoreFromJson(futurePayload),
        throwsA(isA<BackupSchemaMismatchException>()),
      );

      final afterAccounts = await db.select(db.localAccounts).get();
      expect(afterAccounts.length, equals(initialAccounts.length));
    });

    test('rolls back completely when PRAGMA foreign_key_check detects violation',
        () async {
      final now = DateTime.utc(2026, 12, 21, 8, 45, 0);
      final initialAccounts = await db.select(db.localAccounts).get();
      final initialCategories = await db.select(db.localCategories).get();
      await db.into(db.localTransactions).insert(
            LocalTransactionsCompanion.insert(
              id: 'tx-original-safe',
              accountId: initialAccounts.first.id,
              categoryId: Value<String?>(initialCategories.first.id),
              amount: BigInt.from(50000),
              baseAmount: BigInt.from(50000),
              type: 'EXPENSE',
              transactionTime: now,
              createdAt: now,
              updatedAt: now,
            ),
          );

      // Corrupt payload: transaction references non-existent account_id
      final brokenFkPayload = jsonEncode(<String, Object?>{
        'metadata': <String, Object?>{
          'format_version': 1,
          'schema_version': 7,
          'exported_at_utc': '2026-12-21T09:00:00.000Z',
        },
        'tables': <String, Object?>{
          'local_accounts': <Object?>[],
          'local_categories': <Object?>[],
          'local_transactions': <Object?>[
            <String, Object?>{
              'id': 'tx-orphan',
              'account_id': 'non-existent-account',
              'amount': 99000,
              'base_amount': 99000,
              'type': 'EXPENSE',
              'transaction_time': '2026-12-21T09:00:00.000Z',
              'created_at': '2026-12-21T09:00:00.000Z',
              'updated_at': '2026-12-21T09:00:00.000Z',
            },
          ],
        },
      });

      await expectLater(
        () => restoreDataSource.restoreFromJson(brokenFkPayload),
        throwsA(isA<BackupRestoreIntegrityException>()),
      );

      // Original data MUST remain 100% intact (all-or-nothing rollback)
      final afterAccounts = await db.select(db.localAccounts).get();
      final afterTxs = await db.select(db.localTransactions).get();
      expect(afterAccounts.length, equals(initialAccounts.length));
      expect(afterTxs.length, equals(1));
      expect(afterTxs.first.id, equals('tx-original-safe'));
    });

    test('rejects floating-point monetary values in backup JSON', () async {
      final floatMoneyPayload = jsonEncode(<String, Object?>{
        'metadata': <String, Object?>{
          'format_version': 1,
          'schema_version': 7,
          'exported_at_utc': '2026-12-21T09:00:00.000Z',
        },
        'tables': <String, Object?>{
          'local_accounts': <Object?>[
            <String, Object?>{
              'id': 'acc-float',
              'name': 'Float Wallet',
              'type': 'CASH',
              'balance': 12345.67,
              'created_at': '2026-12-21T09:00:00.000Z',
              'updated_at': '2026-12-21T09:00:00.000Z',
            },
          ],
        },
      });

      await expectLater(
        () => restoreDataSource.restoreFromJson(floatMoneyPayload),
        throwsA(isA<BackupRestoreIntegrityException>()),
      );
    });
  });
}
