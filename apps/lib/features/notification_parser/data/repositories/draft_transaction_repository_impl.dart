import 'package:injectable/injectable.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/core/utils/bank_regex_parser.dart';
import 'package:savoryx/features/notification_parser/domain/entities/draft_transaction_entity.dart';
import 'package:savoryx/features/notification_parser/domain/repositories/draft_transaction_repository.dart';

/// Concrete offline-first Drift implementation of [DraftTransactionRepository].
@LazySingleton(as: DraftTransactionRepository)
class DraftTransactionRepositoryImpl implements DraftTransactionRepository {
  const DraftTransactionRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Stream<List<DraftTransactionEntity>> watchPendingDrafts() {
    return _db.draftTransactionDao
        .watchPendingDrafts()
        .map((rows) => rows.map(_mapToEntity).toList(growable: false));
  }

  @override
  Future<DraftTransactionEntity?> saveParsedDraft(
    ParsedBankNotification parsed,
  ) async {
    final row = await _db.draftTransactionDao.insertDraftWithDedupe(
      amount: BigInt.from(parsed.amountMinorUnits),
      merchant: parsed.merchantName,
      sourceBank: parsed.sourceBankLabel,
      sourcePackage: parsed.sourcePackage,
      transactionType: parsed.transactionType.apiValue,
      rawText: parsed.rawText,
      occurredAt: parsed.occurredAt,
    );
    return row == null ? null : _mapToEntity(row);
  }

  @override
  Future<String> approveDraft({
    required String draftId,
    required String accountId,
    String? categoryId,
  }) async {
    final outcome = await _db.draftTransactionDao.approveDraftAtomically(
      draftId: draftId,
      accountId: accountId,
      categoryId: categoryId,
    );
    return outcome.transactionRecord.id;
  }

  @override
  Future<void> dismissDraft(String draftId) {
    return _db.draftTransactionDao.dismissDraft(draftId);
  }

  static DraftTransactionEntity _mapToEntity(LocalDraftTransaction row) {
    final txType = row.transactionType.toUpperCase() == 'INCOME'
        ? ParsedBankTxType.income
        : ParsedBankTxType.expense;

    return DraftTransactionEntity(
      id: row.id,
      amountMinorUnits: row.amount.toInt(),
      merchant: row.merchant,
      sourceBank: row.sourceBank,
      sourcePackage: row.sourcePackage,
      transactionType: txType,
      rawText: row.rawText,
      suggestedCategoryId: row.suggestedCategoryId,
      status: DraftStatus.fromDbString(row.status),
      occurredAt: row.occurredAt,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
