import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:savoryx/core/database/app_database.dart';

/// Thrown when a backup archive targets a newer Drift schema version than the
/// installed Savoryx client supports.
class BackupSchemaMismatchException implements Exception {
  const BackupSchemaMismatchException({
    required this.backupSchemaVersion,
    required this.appSchemaVersion,
  });

  final int backupSchemaVersion;
  final int appSchemaVersion;

  @override
  String toString() =>
      'BackupSchemaMismatchException: backup schema v$backupSchemaVersion is newer than supported app schema v$appSchemaVersion.';
}

/// Thrown when a backup JSON payload is malformed, contains non-integer money,
/// or violates SQLite foreign key integrity (`PRAGMA foreign_key_check`).
class BackupRestoreIntegrityException implements Exception {
  const BackupRestoreIntegrityException(this.message);

  final String message;

  @override
  String toString() => 'BackupRestoreIntegrityException: $message';
}

/// Summary returned after an atomic database restoration commits cleanly.
final class DatabaseRestoreResult {
  DatabaseRestoreResult({
    required this.schemaVersion,
    required this.exportedAtUtc,
    required this.appVersion,
    required this.deviceHint,
    required Map<String, int> restoredTableCounts,
  }) : restoredTableCounts = Map<String, int>.unmodifiable(restoredTableCounts);

  final int schemaVersion;
  final DateTime exportedAtUtc;
  final String appVersion;
  final String deviceHint;
  final Map<String, int> restoredTableCounts;

  int get totalRestoredRecords =>
      restoredTableCounts.values.fold<int>(0, (int a, int b) => a + b);
}

/// Atomically restores a versioned JSON backup dump into [AppDatabase] using an
/// all-or-nothing SQLite transaction guarded by `PRAGMA foreign_key_check` and
/// Schema Version compatibility validation.
class LocalDbRestoreDataSource {
  LocalDbRestoreDataSource({required AppDatabase database})
      : _database = database;

  final AppDatabase _database;

  /// Restores [jsonPayload] into [_database]. Any validation error or foreign
  /// key violation rolls back the entire transaction without losing prior data.
  Future<DatabaseRestoreResult> restoreFromJson(String jsonPayload) async {
    final parsed = _parseAndValidatePayload(jsonPayload);

    // SQLite requires PRAGMA foreign_keys changes outside an active transaction.
    await _database.customStatement('PRAGMA foreign_keys = OFF;');
    try {
      await _database.transaction<void>(() async {
        // 1. Clear dependent tables in reverse FK order + local outbox queue.
        await _database.delete(_database.localOutboxMutations).go();
        await _database.delete(_database.localRegretAudits).go();
        await _database.delete(_database.localCostPerUseItems).go();
        await _database.delete(_database.localDraftTransactions).go();
        await _database.delete(_database.localBudgets).go();
        await _database.delete(_database.localDebts).go();
        await _database.delete(_database.localReconciliationLogs).go();
        await _database.delete(_database.localVaults).go();
        await _database.delete(_database.localTransactions).go();
        await _database.delete(_database.localExchangeRates).go();
        await _database.delete(_database.localCategories).go();
        await _database.delete(_database.localAccounts).go();

        // 2. Batch-insert restored rows in parent-before-child dependency order.
        await _database.batch((Batch batch) {
          if (parsed.accounts.isNotEmpty) {
            batch.insertAll(_database.localAccounts, parsed.accounts);
          }
          if (parsed.categories.isNotEmpty) {
            batch.insertAll(_database.localCategories, parsed.categories);
          }
          if (parsed.exchangeRates.isNotEmpty) {
            batch.insertAll(_database.localExchangeRates, parsed.exchangeRates);
          }
          if (parsed.transactions.isNotEmpty) {
            batch.insertAll(_database.localTransactions, parsed.transactions);
          }
          if (parsed.vaults.isNotEmpty) {
            batch.insertAll(_database.localVaults, parsed.vaults);
          }
          if (parsed.reconciliationLogs.isNotEmpty) {
            batch.insertAll(
              _database.localReconciliationLogs,
              parsed.reconciliationLogs,
            );
          }
          if (parsed.debts.isNotEmpty) {
            batch.insertAll(_database.localDebts, parsed.debts);
          }
          if (parsed.budgets.isNotEmpty) {
            batch.insertAll(_database.localBudgets, parsed.budgets);
          }
          if (parsed.draftTransactions.isNotEmpty) {
            batch.insertAll(
              _database.localDraftTransactions,
              parsed.draftTransactions,
            );
          }
          if (parsed.costPerUseItems.isNotEmpty) {
            batch.insertAll(
              _database.localCostPerUseItems,
              parsed.costPerUseItems,
            );
          }
          if (parsed.regretAudits.isNotEmpty) {
            batch.insertAll(_database.localRegretAudits, parsed.regretAudits);
          }
        });

        // 3. Verify referential integrity BEFORE committing the transaction.
        final fkViolations =
            await _database.customSelect('PRAGMA foreign_key_check;').get();
        if (fkViolations.isNotEmpty) {
          throw BackupRestoreIntegrityException(
            'Foreign key integrity check failed with ${fkViolations.length} violation(s); transaction rolled back.',
          );
        }

        // 4. Rebuild FTS5 index so offline search matches restored ledger rows.
        await _database.customStatement(
          "INSERT INTO transactions_fts(transactions_fts) VALUES('rebuild');",
        );
      });
    } finally {
      await _database.customStatement('PRAGMA foreign_keys = ON;');
    }

    return DatabaseRestoreResult(
      schemaVersion: parsed.schemaVersion,
      exportedAtUtc: parsed.exportedAtUtc,
      appVersion: parsed.appVersion,
      deviceHint: parsed.deviceHint,
      restoredTableCounts: <String, int>{
        'local_accounts': parsed.accounts.length,
        'local_categories': parsed.categories.length,
        'local_exchange_rates': parsed.exchangeRates.length,
        'local_transactions': parsed.transactions.length,
        'local_vaults': parsed.vaults.length,
        'local_reconciliation_logs': parsed.reconciliationLogs.length,
        'local_debts': parsed.debts.length,
        'local_budgets': parsed.budgets.length,
        'local_draft_transactions': parsed.draftTransactions.length,
        'local_cost_per_use_items': parsed.costPerUseItems.length,
        'local_regret_audits': parsed.regretAudits.length,
      },
    );
  }

  _ParsedBackupPayload _parseAndValidatePayload(String jsonPayload) {
    final Object? decoded;
    try {
      decoded = jsonDecode(jsonPayload);
    } catch (e) {
      throw BackupRestoreIntegrityException('Invalid JSON payload: $e');
    }

    if (decoded is! Map<String, Object?>) {
      throw const BackupRestoreIntegrityException(
        'Backup root document must be a JSON object.',
      );
    }

    final metadata = decoded['metadata'];
    final tables = decoded['tables'];
    if (metadata is! Map<String, Object?> || tables is! Map<String, Object?>) {
      throw const BackupRestoreIntegrityException(
        'Backup document is missing required "metadata" or "tables" sections.',
      );
    }

    final schemaVersion = _requireInt(metadata['schema_version'], 'schema_version');
    if (schemaVersion < 1) {
      throw const BackupRestoreIntegrityException(
        'Backup schema_version must be >= 1.',
      );
    }
    if (schemaVersion > _database.schemaVersion) {
      throw BackupSchemaMismatchException(
        backupSchemaVersion: schemaVersion,
        appSchemaVersion: _database.schemaVersion,
      );
    }

    final exportedAtUtc = _parseDateTime(
      metadata['exported_at_utc'],
      'exported_at_utc',
    );
    final appVersion = _optionalString(metadata['app_version']) ?? '1.0.0+1';
    final deviceHint =
        _optionalString(metadata['device_hint']) ?? 'Savoryx Device';

    return _ParsedBackupPayload(
      schemaVersion: schemaVersion,
      exportedAtUtc: exportedAtUtc,
      appVersion: appVersion,
      deviceHint: deviceHint,
      accounts: _parseRows(tables['local_accounts'], _toAccountCompanion),
      categories: _parseRows(tables['local_categories'], _toCategoryCompanion),
      exchangeRates:
          _parseRows(tables['local_exchange_rates'], _toExchangeRateCompanion),
      transactions:
          _parseRows(tables['local_transactions'], _toTransactionCompanion),
      vaults: _parseRows(tables['local_vaults'], _toVaultCompanion),
      reconciliationLogs: _parseRows(
        tables['local_reconciliation_logs'],
        _toReconciliationLogCompanion,
      ),
      debts: _parseRows(tables['local_debts'], _toDebtCompanion),
      budgets: _parseRows(tables['local_budgets'], _toBudgetCompanion),
      draftTransactions: _parseRows(
        tables['local_draft_transactions'],
        _toDraftTransactionCompanion,
      ),
      costPerUseItems: _parseRows(
        tables['local_cost_per_use_items'],
        _toCostPerUseCompanion,
      ),
      regretAudits:
          _parseRows(tables['local_regret_audits'], _toRegretAuditCompanion),
    );
  }

  static List<T> _parseRows<T>(
    Object? rawList,
    T Function(Map<String, Object?> row) mapper,
  ) {
    if (rawList == null) {
      return <T>[];
    }
    if (rawList is! List<Object?>) {
      throw const BackupRestoreIntegrityException(
        'Expected JSON array for backup table rows.',
      );
    }
    final result = <T>[];
    for (final item in rawList) {
      if (item is! Map<String, Object?>) {
        throw const BackupRestoreIntegrityException(
          'Expected JSON object for backup table row.',
        );
      }
      result.add(mapper(item));
    }
    return result;
  }

  static String _requireString(Object? value, String field) {
    if (value is String) {
      return value;
    }
    throw BackupRestoreIntegrityException('Missing or invalid string "$field".');
  }

  static String? _optionalString(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is String) {
      return value;
    }
    throw const BackupRestoreIntegrityException(
      'Expected nullable string field.',
    );
  }

  static int _requireInt(Object? value, String field) {
    if (value is int) {
      return value;
    }
    throw BackupRestoreIntegrityException('Missing or invalid integer "$field".');
  }

  static bool _requireBool(Object? value, String field, {bool fallback = false}) {
    if (value == null) {
      return fallback;
    }
    if (value is bool) {
      return value;
    }
    throw BackupRestoreIntegrityException('Invalid boolean "$field".');
  }

  static BigInt _requireBigInt(Object? value, String field) {
    if (value is int) {
      return BigInt.from(value);
    }
    if (value is String) {
      final parsed = BigInt.tryParse(value);
      if (parsed != null) {
        return parsed;
      }
    }
    throw BackupRestoreIntegrityException(
      'Monetary/int64 field "$field" must be an exact integer (floating-point rejected).',
    );
  }

  static BigInt? _optionalBigInt(Object? value, String field) {
    if (value == null) {
      return null;
    }
    return _requireBigInt(value, field);
  }

  static DateTime _parseDateTime(Object? value, String field) {
    final raw = _requireString(value, field);
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) {
      throw BackupRestoreIntegrityException(
        'Invalid ISO-8601 timestamp for "$field".',
      );
    }
    return parsed.toUtc();
  }

  static DateTime? _optionalDateTime(Object? value, String field) {
    if (value == null) {
      return null;
    }
    return _parseDateTime(value, field);
  }

  static LocalAccountsCompanion _toAccountCompanion(Map<String, Object?> r) =>
      LocalAccountsCompanion.insert(
        id: _requireString(r['id'], 'id'),
        name: _requireString(r['name'], 'name'),
        type: _requireString(r['type'], 'type'),
        balance: Value<BigInt>(_requireBigInt(r['balance'], 'balance')),
        currency: Value<String>(_optionalString(r['currency']) ?? 'IDR'),
        createdAt: _parseDateTime(r['created_at'], 'created_at'),
        updatedAt: _parseDateTime(r['updated_at'], 'updated_at'),
        deletedAt: Value<DateTime?>(_optionalDateTime(r['deleted_at'], 'deleted_at')),
        isSynced: Value<bool>(_requireBool(r['is_synced'], 'is_synced')),
      );

  static LocalCategoriesCompanion _toCategoryCompanion(
    Map<String, Object?> r,
  ) =>
      LocalCategoriesCompanion.insert(
        id: _requireString(r['id'], 'id'),
        name: _requireString(r['name'], 'name'),
        icon: _requireString(r['icon'], 'icon'),
        color: _requireString(r['color'], 'color'),
        isWants: Value<bool>(_requireBool(r['is_wants'], 'is_wants')),
        createdAt: _parseDateTime(r['created_at'], 'created_at'),
        updatedAt: _parseDateTime(r['updated_at'], 'updated_at'),
        deletedAt: Value<DateTime?>(_optionalDateTime(r['deleted_at'], 'deleted_at')),
        isSynced: Value<bool>(_requireBool(r['is_synced'], 'is_synced')),
      );

  static LocalExchangeRatesCompanion _toExchangeRateCompanion(
    Map<String, Object?> r,
  ) =>
      LocalExchangeRatesCompanion.insert(
        baseCurrency: _requireString(r['base_currency'], 'base_currency'),
        targetCurrency: _requireString(r['target_currency'], 'target_currency'),
        rate: _requireBigInt(r['rate'], 'rate'),
        effectiveDate: _parseDateTime(r['effective_date'], 'effective_date'),
        updatedAt: _parseDateTime(r['updated_at'], 'updated_at'),
      );

  static LocalTransactionsCompanion _toTransactionCompanion(
    Map<String, Object?> r,
  ) =>
      LocalTransactionsCompanion.insert(
        id: _requireString(r['id'], 'id'),
        accountId: _requireString(r['account_id'], 'account_id'),
        destinationAccountId:
            Value<String?>(_optionalString(r['destination_account_id'])),
        categoryId: Value<String?>(_optionalString(r['category_id'])),
        amount: _requireBigInt(r['amount'], 'amount'),
        currency: Value<String>(_optionalString(r['currency']) ?? 'IDR'),
        exchangeRateToBase: Value<BigInt>(
          _optionalBigInt(r['exchange_rate_to_base'], 'exchange_rate_to_base') ??
              BigInt.from(1000000),
        ),
        baseAmount: _requireBigInt(r['base_amount'], 'base_amount'),
        type: _requireString(r['type'], 'type'),
        transactionTime:
            _parseDateTime(r['transaction_time'], 'transaction_time'),
        note: Value<String?>(_optionalString(r['note'])),
        isTalangan: Value<bool>(_requireBool(r['is_talangan'], 'is_talangan')),
        createdAt: _parseDateTime(r['created_at'], 'created_at'),
        updatedAt: _parseDateTime(r['updated_at'], 'updated_at'),
        deletedAt: Value<DateTime?>(_optionalDateTime(r['deleted_at'], 'deleted_at')),
        isSynced: Value<bool>(_requireBool(r['is_synced'], 'is_synced')),
      );

  static LocalVaultsCompanion _toVaultCompanion(Map<String, Object?> r) =>
      LocalVaultsCompanion.insert(
        id: _requireString(r['id'], 'id'),
        accountId: _requireString(r['account_id'], 'account_id'),
        name: _requireString(r['name'], 'name'),
        targetAmount: Value<BigInt?>(
          _optionalBigInt(r['target_amount'], 'target_amount'),
        ),
        currentBalance: Value<BigInt>(
          _requireBigInt(r['current_balance'], 'current_balance'),
        ),
        targetDate: Value<DateTime?>(
          _optionalDateTime(r['target_date'], 'target_date'),
        ),
        icon: Value<String>(_optionalString(r['icon']) ?? 'vault'),
        colorHex: Value<String>(_optionalString(r['color_hex']) ?? '#8DB355'),
        isLocked: Value<bool>(_requireBool(r['is_locked'], 'is_locked')),
        createdAt: _parseDateTime(r['created_at'], 'created_at'),
        updatedAt: _parseDateTime(r['updated_at'], 'updated_at'),
        deletedAt: Value<DateTime?>(_optionalDateTime(r['deleted_at'], 'deleted_at')),
        isSynced: Value<bool>(_requireBool(r['is_synced'], 'is_synced')),
      );

  static LocalReconciliationLogsCompanion _toReconciliationLogCompanion(
    Map<String, Object?> r,
  ) =>
      LocalReconciliationLogsCompanion.insert(
        id: _requireString(r['id'], 'id'),
        accountId: _requireString(r['account_id'], 'account_id'),
        adjustmentTransactionId:
            Value<String?>(_optionalString(r['adjustment_transaction_id'])),
        previousBalance: _requireBigInt(r['previous_balance'], 'previous_balance'),
        physicalBalance: _requireBigInt(r['physical_balance'], 'physical_balance'),
        difference: _requireBigInt(r['difference'], 'difference'),
        notes: Value<String>(_optionalString(r['notes']) ?? ''),
        reconciledAt: _parseDateTime(r['reconciled_at'], 'reconciled_at'),
        createdAt: _parseDateTime(r['created_at'], 'created_at'),
        isSynced: Value<bool>(_requireBool(r['is_synced'], 'is_synced')),
      );

  static LocalDebtsCompanion _toDebtCompanion(Map<String, Object?> r) =>
      LocalDebtsCompanion.insert(
        id: _requireString(r['id'], 'id'),
        accountId: Value<String?>(_optionalString(r['account_id'])),
        transactionId: Value<String?>(_optionalString(r['transaction_id'])),
        personName: _requireString(r['person_name'], 'person_name'),
        type: _requireString(r['type'], 'type'),
        totalAmount: _requireBigInt(r['total_amount'], 'total_amount'),
        remainingAmount: _requireBigInt(r['remaining_amount'], 'remaining_amount'),
        dueDate: Value<DateTime?>(_optionalDateTime(r['due_date'], 'due_date')),
        note: Value<String>(_optionalString(r['note']) ?? ''),
        isSettled: Value<bool>(_requireBool(r['is_settled'], 'is_settled')),
        createdAt: _parseDateTime(r['created_at'], 'created_at'),
        updatedAt: _parseDateTime(r['updated_at'], 'updated_at'),
        deletedAt: Value<DateTime?>(_optionalDateTime(r['deleted_at'], 'deleted_at')),
        isSynced: Value<bool>(_requireBool(r['is_synced'], 'is_synced')),
      );

  static LocalBudgetsCompanion _toBudgetCompanion(Map<String, Object?> r) =>
      LocalBudgetsCompanion.insert(
        id: _requireString(r['id'], 'id'),
        categoryId: _requireString(r['category_id'], 'category_id'),
        period: _requireString(r['period'], 'period'),
        allocatedAmount: _requireBigInt(r['allocated_amount'], 'allocated_amount'),
        spentAmount: Value<BigInt>(_requireBigInt(r['spent_amount'], 'spent_amount')),
        rolloverAmount:
            Value<BigInt>(_requireBigInt(r['rollover_amount'], 'rollover_amount')),
        isActive: Value<bool>(
          _requireBool(r['is_active'], 'is_active', fallback: true),
        ),
        createdAt: _parseDateTime(r['created_at'], 'created_at'),
        updatedAt: _parseDateTime(r['updated_at'], 'updated_at'),
        deletedAt: Value<DateTime?>(_optionalDateTime(r['deleted_at'], 'deleted_at')),
        isSynced: Value<bool>(_requireBool(r['is_synced'], 'is_synced')),
      );

  static LocalDraftTransactionsCompanion _toDraftTransactionCompanion(
    Map<String, Object?> r,
  ) =>
      LocalDraftTransactionsCompanion.insert(
        id: _requireString(r['id'], 'id'),
        amount: _requireBigInt(r['amount'], 'amount'),
        merchant: _requireString(r['merchant'], 'merchant'),
        sourceBank: _requireString(r['source_bank'], 'source_bank'),
        sourcePackage: _requireString(r['source_package'], 'source_package'),
        transactionType:
            Value<String>(_optionalString(r['transaction_type']) ?? 'EXPENSE'),
        rawText: _requireString(r['raw_text'], 'raw_text'),
        suggestedCategoryId:
            Value<String?>(_optionalString(r['suggested_category_id'])),
        status: Value<String>(_optionalString(r['status']) ?? 'PENDING'),
        occurredAt: _parseDateTime(r['occurred_at'], 'occurred_at'),
        createdAt: _parseDateTime(r['created_at'], 'created_at'),
        updatedAt: _parseDateTime(r['updated_at'], 'updated_at'),
      );

  static LocalCostPerUseItemsCompanion _toCostPerUseCompanion(
    Map<String, Object?> r,
  ) =>
      LocalCostPerUseItemsCompanion.insert(
        id: _requireString(r['id'], 'id'),
        transactionId: Value<String?>(_optionalString(r['transaction_id'])),
        itemName: _requireString(r['item_name'], 'item_name'),
        purchasePrice: _requireBigInt(r['purchase_price'], 'purchase_price'),
        usageCount: Value<int>(_requireInt(r['usage_count'], 'usage_count')),
        purchasedAt: _parseDateTime(r['purchased_at'], 'purchased_at'),
        createdAt: _parseDateTime(r['created_at'], 'created_at'),
        updatedAt: _parseDateTime(r['updated_at'], 'updated_at'),
        deletedAt: Value<DateTime?>(_optionalDateTime(r['deleted_at'], 'deleted_at')),
        isSynced: Value<bool>(_requireBool(r['is_synced'], 'is_synced')),
      );

  static LocalRegretAuditsCompanion _toRegretAuditCompanion(
    Map<String, Object?> r,
  ) =>
      LocalRegretAuditsCompanion.insert(
        id: _requireString(r['id'], 'id'),
        transactionId: _requireString(r['transaction_id'], 'transaction_id'),
        verdict: _requireString(r['verdict'], 'verdict'),
        reflectionNote: Value<String?>(_optionalString(r['reflection_note'])),
        auditedAt: _parseDateTime(r['audited_at'], 'audited_at'),
        createdAt: _parseDateTime(r['created_at'], 'created_at'),
        updatedAt: _parseDateTime(r['updated_at'], 'updated_at'),
        deletedAt: Value<DateTime?>(_optionalDateTime(r['deleted_at'], 'deleted_at')),
        isSynced: Value<bool>(_requireBool(r['is_synced'], 'is_synced')),
      );
}

final class _ParsedBackupPayload {
  const _ParsedBackupPayload({
    required this.schemaVersion,
    required this.exportedAtUtc,
    required this.appVersion,
    required this.deviceHint,
    required this.accounts,
    required this.categories,
    required this.exchangeRates,
    required this.transactions,
    required this.vaults,
    required this.reconciliationLogs,
    required this.debts,
    required this.budgets,
    required this.draftTransactions,
    required this.costPerUseItems,
    required this.regretAudits,
  });

  final int schemaVersion;
  final DateTime exportedAtUtc;
  final String appVersion;
  final String deviceHint;
  final List<LocalAccountsCompanion> accounts;
  final List<LocalCategoriesCompanion> categories;
  final List<LocalExchangeRatesCompanion> exchangeRates;
  final List<LocalTransactionsCompanion> transactions;
  final List<LocalVaultsCompanion> vaults;
  final List<LocalReconciliationLogsCompanion> reconciliationLogs;
  final List<LocalDebtsCompanion> debts;
  final List<LocalBudgetsCompanion> budgets;
  final List<LocalDraftTransactionsCompanion> draftTransactions;
  final List<LocalCostPerUseItemsCompanion> costPerUseItems;
  final List<LocalRegretAuditsCompanion> regretAudits;
}
