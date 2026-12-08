import 'package:injectable/injectable.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/features/debt/domain/entities/debt_entity.dart';
import 'package:savoryx/features/debt/domain/repositories/debt_repository.dart';

@LazySingleton(as: DebtRepository)
class DebtRepositoryImpl implements DebtRepository {
  const DebtRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Stream<List<DebtEntity>> watchDebts({
    DebtType? type,
    bool includeSettled = false,
  }) {
    return _db.debtDao
        .watchActiveDebts(
          type: type?.toDbString(),
          includeSettled: includeSettled,
        )
        .map((rows) => rows.map(_mapToEntity).toList(growable: false));
  }

  @override
  Future<void> createSplitBillTransaction(SplitBillRequest request) async {
    await _db.debtDao.createSplitBillTransaction(
      accountId: request.accountId,
      categoryId: request.categoryId,
      personName: request.personName,
      personalShare: request.personalShare,
      talanganAmount: request.talanganAmount,
      currency: request.currency,
      exchangeRateToBase: request.exchangeRateToBase,
      personalBaseAmount: request.personalBaseAmount,
      talanganBaseAmount: request.talanganBaseAmount,
      note: request.note,
      dueDate: request.dueDate,
      transactionTime: request.transactionTime,
    );
  }

  DebtEntity _mapToEntity(LocalDebt row) {
    return DebtEntity(
      id: row.id,
      accountId: row.accountId,
      transactionId: row.transactionId,
      personName: row.personName,
      type: DebtType.fromDbString(row.type),
      totalAmount: row.totalAmount,
      remainingAmount: row.remainingAmount,
      dueDate: row.dueDate,
      note: row.note,
      isSettled: row.isSettled,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      deletedAt: row.deletedAt,
      isSynced: row.isSynced,
    );
  }
}
