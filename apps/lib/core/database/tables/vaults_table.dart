import 'package:drift/drift.dart';
import 'package:savoryx/core/database/tables/accounts_table.dart';

@DataClassName('LocalVault')
@TableIndex(name: 'idx_local_vaults_account', columns: {#accountId, #deletedAt})
@TableIndex(name: 'idx_local_vaults_sync', columns: {#isSynced})
class LocalVaults extends Table {
  TextColumn get id => text()();
  TextColumn get accountId => text().references(LocalAccounts, #id)();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  Int64Column get targetAmount => int64().nullable()();
  Int64Column get currentBalance =>
      int64().clientDefault(() => BigInt.zero)();
  DateTimeColumn get targetDate => dateTime().nullable()();
  TextColumn get icon => text().withDefault(const Constant('vault'))();
  TextColumn get colorHex =>
      text().withLength(min: 7, max: 7).withDefault(const Constant('#8DB355'))();
  BoolColumn get isLocked => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>>? get primaryKey => {id};
}
