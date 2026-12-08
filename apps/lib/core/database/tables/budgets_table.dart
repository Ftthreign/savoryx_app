import 'package:drift/drift.dart';
import 'package:savoryx/core/database/tables/categories_table.dart';

@DataClassName('LocalBudget')
@TableIndex(
  name: 'idx_local_budgets_period_cat',
  columns: {#period, #categoryId, #deletedAt},
)
@TableIndex(name: 'idx_local_budgets_sync', columns: {#isSynced})
class LocalBudgets extends Table {
  TextColumn get id => text()();
  TextColumn get categoryId => text().references(LocalCategories, #id)();
  TextColumn get period => text().withLength(min: 7, max: 7)(); // YYYY-MM
  Int64Column get allocatedAmount => int64()();
  Int64Column get spentAmount => int64().clientDefault(() => BigInt.zero)();
  Int64Column get rolloverAmount => int64().clientDefault(() => BigInt.zero)();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>>? get primaryKey => {id};
}
