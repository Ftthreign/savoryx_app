import 'package:injectable/injectable.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/features/debt/domain/repositories/debt_repository.dart';

@LazySingleton(as: DebtRepository)
class DebtRepositoryImpl implements DebtRepository {
  const DebtRepositoryImpl(this._db);

  final AppDatabase _db;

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
}
