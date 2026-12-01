import 'package:drift/drift.dart';
import 'package:savoryx/core/database/tables/accounts_table.dart';

@DataClassName('LocalReconciliationLog')
@TableIndex(
  name: 'idx_local_reconcile_account_date',
  columns: {#accountId, #reconciledAt},
)
@TableIndex(name: 'idx_local_reconcile_sync', columns: {#isSynced})
class LocalReconciliationLogs extends Table {
  TextColumn get id => text()();
  TextColumn get accountId => text().references(LocalAccounts, #id)();
  TextColumn get adjustmentTransactionId => text().nullable()();
  Int64Column get previousBalance => int64()();
  Int64Column get physicalBalance => int64()();
  Int64Column get difference => int64()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get reconciledAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>>? get primaryKey => {id};
}
