import 'package:drift/drift.dart';

/// Stores 14-Day Regret Audit verdicts (`SATISFIED`, `NEUTRAL`, `REGRET`) for Wants purchases.
@DataClassName('LocalRegretAudit')
@TableIndex(name: 'idx_regret_audits_tx', columns: {#transactionId, #deletedAt})
@TableIndex(name: 'idx_regret_audits_audited', columns: {#auditedAt})
class LocalRegretAudits extends Table {
  TextColumn get id => text()();
  TextColumn get transactionId => text().unique()();
  TextColumn get verdict => text()();
  TextColumn get reflectionNote => text().nullable()();
  DateTimeColumn get auditedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>>? get primaryKey => {id};
}
