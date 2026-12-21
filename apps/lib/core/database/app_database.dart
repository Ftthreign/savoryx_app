// ignore_for_file: unused_field

import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import 'package:savoryx/core/database/connection/native.dart' as impl;
import 'package:savoryx/core/database/daos/account_dao.dart';
import 'package:savoryx/core/database/daos/behavioral_dao.dart';
import 'package:savoryx/core/database/daos/budget_dao.dart';
import 'package:savoryx/core/database/daos/category_dao.dart';
import 'package:savoryx/core/database/daos/debt_dao.dart';
import 'package:savoryx/core/database/daos/draft_transaction_dao.dart';
import 'package:savoryx/core/database/daos/exchange_rate_dao.dart';
import 'package:savoryx/core/database/daos/fts_search_dao.dart';
import 'package:savoryx/core/database/daos/outbox_dao.dart';
import 'package:savoryx/core/database/daos/reconciliation_dao.dart';
import 'package:savoryx/core/database/daos/transaction_dao.dart';
import 'package:savoryx/core/database/daos/vault_dao.dart';
import 'package:savoryx/core/database/tables/accounts_table.dart';
import 'package:savoryx/core/database/tables/budgets_table.dart';
import 'package:savoryx/core/database/tables/categories_table.dart';
import 'package:savoryx/core/database/tables/cost_per_use_items_table.dart';
import 'package:savoryx/core/database/tables/debts_table.dart';
import 'package:savoryx/core/database/tables/draft_transactions_table.dart';
import 'package:savoryx/core/database/tables/exchange_rates_table.dart';
import 'package:savoryx/core/database/tables/outbox_mutations_table.dart';
import 'package:savoryx/core/database/tables/reconciliation_logs_table.dart';
import 'package:savoryx/core/database/tables/regret_audits_table.dart';
import 'package:savoryx/core/database/tables/transactions_fts_table.dart';
import 'package:savoryx/core/database/tables/transactions_table.dart';
import 'package:savoryx/core/database/tables/vaults_table.dart';

part 'app_database.g.dart';

@lazySingleton
@DriftDatabase(
  tables: [
    LocalAccounts,
    LocalCategories,
    LocalTransactions,
    LocalExchangeRates,
    LocalOutboxMutations,
    LocalVaults,
    LocalReconciliationLogs,
    LocalDebts,
    LocalBudgets,
    LocalDraftTransactions,
    LocalCostPerUseItems,
    LocalRegretAudits,
  ],
  daos: [
    AccountDao,
    CategoryDao,
    TransactionDao,
    FtsSearchDao,
    ExchangeRateDao,
    OutboxDao,
    VaultDao,
    ReconciliationDao,
    DebtDao,
    BudgetDao,
    DraftTransactionDao,
    BehavioralDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(impl.connect());
  AppDatabase.executor(super.executor);
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
        await _createFtsTableAndTriggers();
        await seedDefaultData();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          await m.createTable(localOutboxMutations);
        }
        if (from < 3) {
          await m.addColumn(
            localTransactions,
            localTransactions.destinationAccountId,
          );
          await m.addColumn(
            localTransactions,
            localTransactions.isTalangan,
          );
        }
        if (from < 4) {
          await m.createTable(localVaults);
          await m.createTable(localReconciliationLogs);
        }
        if (from < 5) {
          await m.createTable(localDebts);
          await m.createTable(localBudgets);
        }
        if (from < 6) {
          await m.createTable(localDraftTransactions);
        }
        if (from < 7) {
          await m.createTable(localCostPerUseItems);
          await m.createTable(localRegretAudits);
        }
      },
      beforeOpen: (OpeningDetails details) async {
        await _createFtsTableAndTriggers();
      },
    );
  }

  Future<void> _createFtsTableAndTriggers() async {
    await customStatement(TransactionsFtsTable.createTableSql);
    await customStatement(TransactionsFtsTable.createInsertTriggerSql);
    await customStatement(TransactionsFtsTable.createUpdateTriggerSql);
    await customStatement(TransactionsFtsTable.createDeleteTriggerSql);
    await customStatement(TransactionsFtsTable.backfillSql);
  }

  Future<void> seedDefaultData() async {
    final now = DateTime.now().toUtc();
    const uuid = Uuid();

    final defaultAccounts = [
      LocalAccountsCompanion.insert(
        id: uuid.v7(),
        name: 'Kas Tunai',
        type: 'CASH',
        balance: Value(BigInt.zero),
        currency: const Value('IDR'),
        createdAt: now,
        updatedAt: now,
        isSynced: const Value(false),
      ),
      LocalAccountsCompanion.insert(
        id: uuid.v7(),
        name: 'Rekening BCA',
        type: 'BANK',
        balance: Value(BigInt.zero),
        currency: const Value('IDR'),
        createdAt: now,
        updatedAt: now,
        isSynced: const Value(false),
      ),
      LocalAccountsCompanion.insert(
        id: uuid.v7(),
        name: 'Dompet GoPay',
        type: 'E_WALLET',
        balance: Value(BigInt.zero),
        currency: const Value('IDR'),
        createdAt: now,
        updatedAt: now,
        isSynced: const Value(false),
      ),
      LocalAccountsCompanion.insert(
        id: uuid.v7(),
        name: 'Rekening Mandiri',
        type: 'BANK',
        balance: Value(BigInt.zero),
        currency: const Value('IDR'),
        createdAt: now,
        updatedAt: now,
        isSynced: const Value(false),
      ),
    ];

    final defaultCategories = [
      LocalCategoriesCompanion.insert(
        id: uuid.v7(),
        name: 'Makan Pokok',
        icon: 'utensils',
        color: '#8DB355',
        isWants: const Value(false),
        createdAt: now,
        updatedAt: now,
        isSynced: const Value(false),
      ),
      LocalCategoriesCompanion.insert(
        id: uuid.v7(),
        name: 'Transportasi',
        icon: 'bus',
        color: '#4A90E2',
        isWants: const Value(false),
        createdAt: now,
        updatedAt: now,
        isSynced: const Value(false),
      ),
      LocalCategoriesCompanion.insert(
        id: uuid.v7(),
        name: 'Tagihan & Utilitas',
        icon: 'receipt',
        color: '#F5A623',
        isWants: const Value(false),
        createdAt: now,
        updatedAt: now,
        isSynced: const Value(false),
      ),
      LocalCategoriesCompanion.insert(
        id: uuid.v7(),
        name: 'Kesehatan',
        icon: 'heart-pulse',
        color: '#D90000',
        isWants: const Value(false),
        createdAt: now,
        updatedAt: now,
        isSynced: const Value(false),
      ),
      LocalCategoriesCompanion.insert(
        id: uuid.v7(),
        name: 'Ngopi & Kafe',
        icon: 'coffee',
        color: '#FFEA93',
        isWants: const Value(true),
        createdAt: now,
        updatedAt: now,
        isSynced: const Value(false),
      ),
      LocalCategoriesCompanion.insert(
        id: uuid.v7(),
        name: 'Hiburan & Streaming',
        icon: 'film',
        color: '#BD10E0',
        isWants: const Value(true),
        createdAt: now,
        updatedAt: now,
        isSynced: const Value(false),
      ),
      LocalCategoriesCompanion.insert(
        id: uuid.v7(),
        name: 'Belanja & Hobi',
        icon: 'bag-shopping',
        color: '#50E3C2',
        isWants: const Value(true),
        createdAt: now,
        updatedAt: now,
        isSynced: const Value(false),
      ),
      LocalCategoriesCompanion.insert(
        id: uuid.v7(),
        name: 'Liburan & Healing',
        icon: 'plane',
        color: '#9013FE',
        isWants: const Value(true),
        createdAt: now,
        updatedAt: now,
        isSynced: const Value(false),
      ),
    ];

    await batch((b) {
      b.insertAll(localAccounts, defaultAccounts);
      b.insertAll(localCategories, defaultCategories);
    });
  }
}
