import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/database/app_database.dart';

void main() {
  group('AppDatabase Initialization & Isolate-Ready Schema Tests', () {
    late AppDatabase database;

    setUp(() {
      // Use in-memory NativeDatabase for fast, hermetic unit tests
      database = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await database.close();
    });

    test('schemaVersion should be 7 with sprint 5, 6, 7, and 8 tables', () async {
      expect(database.schemaVersion, equals(7));

      final cols = await database
          .customSelect("PRAGMA table_info('local_transactions')")
          .get();
      final colNames = cols.map((r) => r.read<String>('name')).toSet();
      expect(colNames, contains('destination_account_id'));
      expect(colNames, contains('is_talangan'));

      final featureTables = await database
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name IN ('local_vaults', 'local_reconciliation_logs', 'local_debts', 'local_budgets', 'local_draft_transactions', 'local_cost_per_use_items', 'local_regret_audits')",
          )
          .get();
      expect(featureTables.length, equals(7));
    });

    test('registers local_outbox_mutations table and indexes in sqlite_master',
        () async {
      final tables = await database
          .customSelect(
              "SELECT name FROM sqlite_master WHERE type='table' AND name='local_outbox_mutations'")
          .get();
      expect(tables.length, equals(1));

      final indexes = await database
          .customSelect("SELECT name FROM sqlite_master WHERE type='index'")
          .get();
      final indexNames = indexes.map((r) => r.read<String>('name')).toSet();
      expect(indexNames, contains('idx_outbox_created_at'));
      expect(indexNames, contains('idx_outbox_entity_lookup'));
    });

    test('can open and execute pragma checks on database', () async {
      // Verify database can be initialized and queried cleanly
      final result =
          await database.customSelect('SELECT 1 AS alive').getSingle();
      expect(result.read<int>('alive'), equals(1));
    });

    test('database handles multiple queries concurrently without deadlock',
        () async {
      final futures = List.generate(
        10,
        (i) => database.customSelect('SELECT ? AS idx', variables: [
          Variable.withInt(i),
        ]).getSingle(),
      );

      final results = await Future.wait(futures);
      for (var i = 0; i < 10; i++) {
        expect(results[i].read<int>('idx'), equals(i));
      }
    });
  });
}
