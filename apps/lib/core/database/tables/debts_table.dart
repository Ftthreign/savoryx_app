import 'package:drift/drift.dart';
import 'package:savoryx/core/database/tables/accounts_table.dart';

@DataClassName('LocalDebt')
@TableIndex(
  name: 'idx_local_debts_active_due',
  columns: {#deletedAt, #isSettled, #dueDate},
)
@TableIndex(name: 'idx_local_debts_sync', columns: {#isSynced})
class LocalDebts extends Table {
  TextColumn get id => text()();
  TextColumn get accountId => text().nullable().references(LocalAccounts, #id)();
  TextColumn get transactionId => text().nullable()();
  TextColumn get personName => text().withLength(min: 1, max: 100)();
  TextColumn get type => text()(); // 'LENT' or 'BORROWED'
  Int64Column get totalAmount => int64()();
  Int64Column get remainingAmount => int64()();
  DateTimeColumn get dueDate => dateTime().nullable()();
  TextColumn get note => text().withDefault(const Constant(''))();
  BoolColumn get isSettled => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>>? get primaryKey => {id};
}
