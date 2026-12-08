import 'package:injectable/injectable.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/core/database/daos/reconciliation_dao.dart';

/// Local (Drift/SQLite) contract for physical balance reconciliation.
abstract interface class ReconciliationLocalDataSource {
  /// Atomically reconciles [accountId] to [physicalBalance] (minor units).
  Future<ReconciliationOutcome> reconcile({
    required String accountId,
    required BigInt physicalBalance,
    String notes = '',
  });

  Stream<List<LocalReconciliationLog>> watchLogs(String accountId);

  Future<List<LocalReconciliationLog>> getLogs(String accountId);
}

@LazySingleton(as: ReconciliationLocalDataSource)
class ReconciliationLocalDataSourceImpl
    implements ReconciliationLocalDataSource {
  ReconciliationLocalDataSourceImpl(this._db);

  final AppDatabase _db;

  @override
  Future<ReconciliationOutcome> reconcile({
    required String accountId,
    required BigInt physicalBalance,
    String notes = '',
  }) {
    return _db.reconciliationDao.reconcileAccount(
      accountId: accountId,
      physicalBalance: physicalBalance,
      notes: notes,
    );
  }

  @override
  Stream<List<LocalReconciliationLog>> watchLogs(String accountId) {
    return _db.reconciliationDao.watchLogsByAccount(accountId);
  }

  @override
  Future<List<LocalReconciliationLog>> getLogs(String accountId) {
    return _db.reconciliationDao.getLogsByAccount(accountId);
  }
}
