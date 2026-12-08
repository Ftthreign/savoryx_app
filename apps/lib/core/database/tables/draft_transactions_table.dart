import 'package:drift/drift.dart';

/// Local-only inbox of parsed banking/QRIS notification drafts awaiting review.
/// Never enqueued to [LocalOutboxMutations]; raw notification text stays offline on-device.
@DataClassName('LocalDraftTransaction')
@TableIndex(name: 'idx_draft_tx_status_occurred', columns: {#status, #occurredAt})
@TableIndex(
  name: 'idx_draft_tx_dedupe',
  columns: {#sourcePackage, #amount, #merchant, #createdAt},
)
class LocalDraftTransactions extends Table {
  TextColumn get id => text()();
  Int64Column get amount => int64()();
  TextColumn get merchant => text()();
  TextColumn get sourceBank => text()();
  TextColumn get sourcePackage => text()();
  TextColumn get transactionType => text().withDefault(const Constant('EXPENSE'))();
  TextColumn get rawText => text()();
  TextColumn get suggestedCategoryId => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('PENDING'))();
  DateTimeColumn get occurredAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>>? get primaryKey => {id};
}
