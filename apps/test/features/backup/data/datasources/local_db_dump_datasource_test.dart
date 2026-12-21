import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/features/backup/data/datasources/local_db_dump_datasource.dart';

void main() {
  late AppDatabase db;
  late LocalDbDumpDataSource dumpDataSource;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dumpDataSource = LocalDbDumpDataSource(
      database: db,
      clock: () => DateTime.utc(2026, 12, 21, 8, 0, 0),
    );
    // Trigger onCreate + default seeds
    await db.select(db.localAccounts).get();
  });

  tearDown(() async {
    await db.close();
  });

  group('LocalDbDumpDataSource (Task #136)', () {
    test(
        'extracts all 11 Drift tables with strict integer minor-unit precision',
        () async {
      final now = DateTime.utc(2026, 12, 21, 7, 30, 0);
      final accounts = await db.select(db.localAccounts).get();
      final categories = await db.select(db.localCategories).get();
      final accountId = accounts.first.id;
      final categoryId = categories.first.id;

      await db.into(db.localTransactions).insert(
            LocalTransactionsCompanion.insert(
              id: 'tx-dump-1',
              accountId: accountId,
              categoryId: Value<String?>(categoryId),
              amount: BigInt.from(185500),
              baseAmount: BigInt.from(185500),
              type: 'EXPENSE',
              transactionTime: now,
              note: const Value<String?>('Kopi & makan siang'),
              createdAt: now,
              updatedAt: now,
            ),
          );

      await db.into(db.localVaults).insert(
            LocalVaultsCompanion.insert(
              id: 'vault-dump-1',
              accountId: accountId,
              name: 'Dana Darurat',
              targetAmount: Value<BigInt?>(BigInt.from(15000000)),
              currentBalance: Value<BigInt>(BigInt.from(4250000)),
              createdAt: now,
              updatedAt: now,
            ),
          );

      await db.into(db.localCostPerUseItems).insert(
            LocalCostPerUseItemsCompanion.insert(
              id: 'cpu-dump-1',
              itemName: 'Sepatu Lari',
              purchasePrice: BigInt.from(1200000),
              usageCount: const Value<int>(12),
              purchasedAt: now,
              createdAt: now,
              updatedAt: now,
            ),
          );

      final result = await dumpDataSource.extractDump(
        appVersion: '1.0.0+1',
        deviceHint: 'Pixel 8',
      );

      expect(result.schemaVersion, equals(7));
      expect(result.tableCounts.keys, containsAll(LocalDbDumpDataSource.backedUpTableNames));
      expect(result.tableCounts['local_transactions'], equals(1));
      expect(result.tableCounts['local_vaults'], equals(1));
      expect(result.tableCounts['local_cost_per_use_items'], equals(1));

      final decoded = jsonDecode(result.jsonPayload) as Map<String, Object?>;
      final metadata = decoded['metadata']! as Map<String, Object?>;
      expect(metadata['schema_version'], equals(7));
      expect(metadata['format_version'], equals(1));

      final tables = decoded['tables']! as Map<String, Object?>;
      final txList = tables['local_transactions']! as List<Object?>;
      final firstTx = txList.first! as Map<String, Object?>;
      expect(firstTx['amount'], isA<int>());
      expect(firstTx['amount'], equals(185500));
      expect(firstTx['base_amount'], isA<int>());
      expect(firstTx['base_amount'], equals(185500));
    });

    test('extracts 5,000 ledger records within 500ms benchmark budget', () async {
      final now = DateTime.utc(2026, 12, 21, 8, 0, 0);
      final accounts = await db.select(db.localAccounts).get();
      final categories = await db.select(db.localCategories).get();
      final accountId = accounts.first.id;
      final categoryId = categories.first.id;

      await db.batch((Batch batch) {
        batch.insertAll(
          db.localTransactions,
          List<LocalTransactionsCompanion>.generate(
            5000,
            (int i) => LocalTransactionsCompanion.insert(
              id: 'tx-bench-$i',
              accountId: accountId,
              categoryId: Value<String?>(categoryId),
              amount: BigInt.from(15000 + i),
              baseAmount: BigInt.from(15000 + i),
              type: 'EXPENSE',
              transactionTime: now.subtract(Duration(minutes: i)),
              createdAt: now,
              updatedAt: now,
            ),
          ),
        );
      });

      final sw = Stopwatch()..start();
      final result = await dumpDataSource.extractDump();
      sw.stop();

      expect(result.tableCounts['local_transactions'], equals(5000));
      expect(
        sw.elapsedMilliseconds,
        lessThan(500),
        reason:
            'Extracting 5,000 ledger rows took ${sw.elapsedMilliseconds}ms (budget: < 500ms).',
      );
    });
  });
}
