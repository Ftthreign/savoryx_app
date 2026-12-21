import 'dart:convert';

import 'package:savoryx/core/database/app_database.dart';

/// Output of extracting a consistent JSON snapshot from [AppDatabase].
final class DatabaseDumpResult {
  DatabaseDumpResult({
    required this.schemaVersion,
    required this.exportedAtUtc,
    required this.appVersion,
    required this.deviceHint,
    required Map<String, int> tableCounts,
    required this.jsonPayload,
  }) : tableCounts = Map<String, int>.unmodifiable(tableCounts);

  final int schemaVersion;
  final DateTime exportedAtUtc;
  final String appVersion;
  final String deviceHint;
  final Map<String, int> tableCounts;
  final String jsonPayload;

  int get totalRecords =>
      tableCounts.values.fold<int>(0, (int a, int b) => a + b);
}

/// Extracts all user ledger tables from local Drift/SQLite [AppDatabase] into a
/// versioned JSON payload while preserving strict integer minor-unit precision
/// (zero floating-point conversions).
class LocalDbDumpDataSource {
  LocalDbDumpDataSource({
    required AppDatabase database,
    DateTime Function()? clock,
  })  : _database = database,
        _clock = clock ?? DateTime.now;

  static const int formatVersion = 1;

  /// Canonical dependency-ordered table list included in `.svrxbk` dumps.
  static const List<String> backedUpTableNames = <String>[
    'local_accounts',
    'local_categories',
    'local_exchange_rates',
    'local_transactions',
    'local_vaults',
    'local_reconciliation_logs',
    'local_debts',
    'local_budgets',
    'local_draft_transactions',
    'local_cost_per_use_items',
    'local_regret_audits',
  ];

  final AppDatabase _database;
  final DateTime Function() _clock;

  /// Reads all 11 user tables inside a single read-consistent transaction and
  /// returns the versioned JSON payload + metadata.
  Future<DatabaseDumpResult> extractDump({
    String appVersion = '1.0.0+1',
    String deviceHint = 'Savoryx Android',
  }) async {
    final exportedAtUtc = _clock().toUtc();

    final snapshot = await _database.transaction<Map<String, List<Map<String, Object?>>>>(
      () async {
        final accounts = await _database.select(_database.localAccounts).get();
        final categories =
            await _database.select(_database.localCategories).get();
        final exchangeRates =
            await _database.select(_database.localExchangeRates).get();
        final transactions =
            await _database.select(_database.localTransactions).get();
        final vaults = await _database.select(_database.localVaults).get();
        final reconciliationLogs =
            await _database.select(_database.localReconciliationLogs).get();
        final debts = await _database.select(_database.localDebts).get();
        final budgets = await _database.select(_database.localBudgets).get();
        final draftTransactions =
            await _database.select(_database.localDraftTransactions).get();
        final costPerUseItems =
            await _database.select(_database.localCostPerUseItems).get();
        final regretAudits =
            await _database.select(_database.localRegretAudits).get();

        return <String, List<Map<String, Object?>>>{
          'local_accounts': accounts.map(_serializeAccount).toList(),
          'local_categories': categories.map(_serializeCategory).toList(),
          'local_exchange_rates':
              exchangeRates.map(_serializeExchangeRate).toList(),
          'local_transactions':
              transactions.map(_serializeTransaction).toList(),
          'local_vaults': vaults.map(_serializeVault).toList(),
          'local_reconciliation_logs':
              reconciliationLogs.map(_serializeReconciliationLog).toList(),
          'local_debts': debts.map(_serializeDebt).toList(),
          'local_budgets': budgets.map(_serializeBudget).toList(),
          'local_draft_transactions':
              draftTransactions.map(_serializeDraftTransaction).toList(),
          'local_cost_per_use_items':
              costPerUseItems.map(_serializeCostPerUseItem).toList(),
          'local_regret_audits':
              regretAudits.map(_serializeRegretAudit).toList(),
        };
      },
    );

    final tableCounts = <String, int>{
      for (final entry in snapshot.entries) entry.key: entry.value.length,
    };

    final document = <String, Object?>{
      'metadata': <String, Object?>{
        'format_version': formatVersion,
        'schema_version': _database.schemaVersion,
        'exported_at_utc': exportedAtUtc.toIso8601String(),
        'app_version': appVersion,
        'device_hint': deviceHint,
        'table_counts': tableCounts,
      },
      'tables': snapshot,
    };

    return DatabaseDumpResult(
      schemaVersion: _database.schemaVersion,
      exportedAtUtc: exportedAtUtc,
      appVersion: appVersion,
      deviceHint: deviceHint,
      tableCounts: tableCounts,
      jsonPayload: jsonEncode(document),
    );
  }

  static String? _isoOrNull(DateTime? dt) => dt?.toUtc().toIso8601String();

  static Map<String, Object?> _serializeAccount(LocalAccount row) =>
      <String, Object?>{
        'id': row.id,
        'name': row.name,
        'type': row.type,
        'balance': row.balance.toInt(),
        'currency': row.currency,
        'created_at': row.createdAt.toUtc().toIso8601String(),
        'updated_at': row.updatedAt.toUtc().toIso8601String(),
        'deleted_at': _isoOrNull(row.deletedAt),
        'is_synced': row.isSynced,
      };

  static Map<String, Object?> _serializeCategory(LocalCategory row) =>
      <String, Object?>{
        'id': row.id,
        'name': row.name,
        'icon': row.icon,
        'color': row.color,
        'is_wants': row.isWants,
        'created_at': row.createdAt.toUtc().toIso8601String(),
        'updated_at': row.updatedAt.toUtc().toIso8601String(),
        'deleted_at': _isoOrNull(row.deletedAt),
        'is_synced': row.isSynced,
      };

  static Map<String, Object?> _serializeExchangeRate(LocalExchangeRate row) =>
      <String, Object?>{
        'base_currency': row.baseCurrency,
        'target_currency': row.targetCurrency,
        'rate': row.rate.toInt(),
        'effective_date': row.effectiveDate.toUtc().toIso8601String(),
        'updated_at': row.updatedAt.toUtc().toIso8601String(),
      };

  static Map<String, Object?> _serializeTransaction(LocalTransaction row) =>
      <String, Object?>{
        'id': row.id,
        'account_id': row.accountId,
        'destination_account_id': row.destinationAccountId,
        'category_id': row.categoryId,
        'amount': row.amount.toInt(),
        'currency': row.currency,
        'exchange_rate_to_base': row.exchangeRateToBase.toInt(),
        'base_amount': row.baseAmount.toInt(),
        'type': row.type,
        'transaction_time': row.transactionTime.toUtc().toIso8601String(),
        'note': row.note,
        'is_talangan': row.isTalangan,
        'created_at': row.createdAt.toUtc().toIso8601String(),
        'updated_at': row.updatedAt.toUtc().toIso8601String(),
        'deleted_at': _isoOrNull(row.deletedAt),
        'is_synced': row.isSynced,
      };

  static Map<String, Object?> _serializeVault(LocalVault row) =>
      <String, Object?>{
        'id': row.id,
        'account_id': row.accountId,
        'name': row.name,
        'target_amount': row.targetAmount?.toInt(),
        'current_balance': row.currentBalance.toInt(),
        'target_date': _isoOrNull(row.targetDate),
        'icon': row.icon,
        'color_hex': row.colorHex,
        'is_locked': row.isLocked,
        'created_at': row.createdAt.toUtc().toIso8601String(),
        'updated_at': row.updatedAt.toUtc().toIso8601String(),
        'deleted_at': _isoOrNull(row.deletedAt),
        'is_synced': row.isSynced,
      };

  static Map<String, Object?> _serializeReconciliationLog(
    LocalReconciliationLog row,
  ) =>
      <String, Object?>{
        'id': row.id,
        'account_id': row.accountId,
        'adjustment_transaction_id': row.adjustmentTransactionId,
        'previous_balance': row.previousBalance.toInt(),
        'physical_balance': row.physicalBalance.toInt(),
        'difference': row.difference.toInt(),
        'notes': row.notes,
        'reconciled_at': row.reconciledAt.toUtc().toIso8601String(),
        'created_at': row.createdAt.toUtc().toIso8601String(),
        'is_synced': row.isSynced,
      };

  static Map<String, Object?> _serializeDebt(LocalDebt row) =>
      <String, Object?>{
        'id': row.id,
        'account_id': row.accountId,
        'transaction_id': row.transactionId,
        'person_name': row.personName,
        'type': row.type,
        'total_amount': row.totalAmount.toInt(),
        'remaining_amount': row.remainingAmount.toInt(),
        'due_date': _isoOrNull(row.dueDate),
        'note': row.note,
        'is_settled': row.isSettled,
        'created_at': row.createdAt.toUtc().toIso8601String(),
        'updated_at': row.updatedAt.toUtc().toIso8601String(),
        'deleted_at': _isoOrNull(row.deletedAt),
        'is_synced': row.isSynced,
      };

  static Map<String, Object?> _serializeBudget(LocalBudget row) =>
      <String, Object?>{
        'id': row.id,
        'category_id': row.categoryId,
        'period': row.period,
        'allocated_amount': row.allocatedAmount.toInt(),
        'spent_amount': row.spentAmount.toInt(),
        'rollover_amount': row.rolloverAmount.toInt(),
        'is_active': row.isActive,
        'created_at': row.createdAt.toUtc().toIso8601String(),
        'updated_at': row.updatedAt.toUtc().toIso8601String(),
        'deleted_at': _isoOrNull(row.deletedAt),
        'is_synced': row.isSynced,
      };

  static Map<String, Object?> _serializeDraftTransaction(
    LocalDraftTransaction row,
  ) =>
      <String, Object?>{
        'id': row.id,
        'amount': row.amount.toInt(),
        'merchant': row.merchant,
        'source_bank': row.sourceBank,
        'source_package': row.sourcePackage,
        'transaction_type': row.transactionType,
        'raw_text': row.rawText,
        'suggested_category_id': row.suggestedCategoryId,
        'status': row.status,
        'occurred_at': row.occurredAt.toUtc().toIso8601String(),
        'created_at': row.createdAt.toUtc().toIso8601String(),
        'updated_at': row.updatedAt.toUtc().toIso8601String(),
      };

  static Map<String, Object?> _serializeCostPerUseItem(
    LocalCostPerUseItem row,
  ) =>
      <String, Object?>{
        'id': row.id,
        'transaction_id': row.transactionId,
        'item_name': row.itemName,
        'purchase_price': row.purchasePrice.toInt(),
        'usage_count': row.usageCount,
        'purchased_at': row.purchasedAt.toUtc().toIso8601String(),
        'created_at': row.createdAt.toUtc().toIso8601String(),
        'updated_at': row.updatedAt.toUtc().toIso8601String(),
        'deleted_at': _isoOrNull(row.deletedAt),
        'is_synced': row.isSynced,
      };

  static Map<String, Object?> _serializeRegretAudit(LocalRegretAudit row) =>
      <String, Object?>{
        'id': row.id,
        'transaction_id': row.transactionId,
        'verdict': row.verdict,
        'reflection_note': row.reflectionNote,
        'audited_at': row.auditedAt.toUtc().toIso8601String(),
        'created_at': row.createdAt.toUtc().toIso8601String(),
        'updated_at': row.updatedAt.toUtc().toIso8601String(),
        'deleted_at': _isoOrNull(row.deletedAt),
        'is_synced': row.isSynced,
      };
}
