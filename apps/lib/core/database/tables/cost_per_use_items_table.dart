import 'package:drift/drift.dart';

/// Tracks high-value purchases locally to evaluate real Cost-per-Use over time.
@DataClassName('LocalCostPerUseItem')
@TableIndex(name: 'idx_cost_per_use_active', columns: {#deletedAt, #updatedAt})
class LocalCostPerUseItems extends Table {
  TextColumn get id => text()();
  TextColumn get transactionId => text().nullable()();
  TextColumn get itemName => text().withLength(min: 1, max: 120)();
  Int64Column get purchasePrice => int64()();
  IntColumn get usageCount => integer().withDefault(const Constant(1))();
  DateTimeColumn get purchasedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>>? get primaryKey => {id};
}
