import 'package:drift/drift.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/core/database/daos/outbox_dao.dart';
import 'package:savoryx/core/database/tables/accounts_table.dart';
import 'package:savoryx/core/database/tables/categories_table.dart';
import 'package:savoryx/core/database/tables/draft_transactions_table.dart';
import 'package:savoryx/core/database/tables/transactions_table.dart';
import 'package:savoryx/core/error/exceptions.dart';
import 'package:uuid/uuid.dart';

part 'draft_transaction_dao.g.dart';

/// Persisted lifecycle statuses for [LocalDraftTransactions].
abstract final class DraftTransactionStatus {
  static const String pending = 'PENDING';
  static const String approved = 'APPROVED';
  static const String dismissed = 'DISMISSED';

  static bool isValid(String value) =>
      value == pending || value == approved || value == dismissed;
}

/// Output of an atomic one-tap Quick Approve operation.
class DraftApproveOutcome {
  const DraftApproveOutcome({
    required this.draft,
    required this.transactionRecord,
    required this.account,
  });

  final LocalDraftTransaction draft;
  final LocalTransaction transactionRecord;
  final LocalAccount account;
}

@DriftAccessor(
  tables: [
    LocalDraftTransactions,
    LocalTransactions,
    LocalAccounts,
    LocalCategories,
  ],
)
class DraftTransactionDao extends DatabaseAccessor<AppDatabase>
    with _$DraftTransactionDaoMixin {
  DraftTransactionDao(super.db);

  static const Uuid _uuid = Uuid();
  static const Duration _dedupeWindow = Duration(seconds: 5);

  /// Keyword mapping from normalized Indonesian/English merchant tokens to category keywords.
  static const Map<String, List<String>> _keywordBuckets = <String, List<String>>{
    'ngopi': <String>['kopi', 'coffee', 'starbucks', 'kenangan', 'fore', 'tuku', 'janji jiwa', 'jco', 'cafe', 'kafe'],
    'kafe': <String>['kopi', 'coffee', 'starbucks', 'kenangan', 'fore', 'tuku', 'janji jiwa', 'jco', 'cafe', 'kafe'],
    'makan': <String>['warteg', 'resto', 'warung', 'ayam', 'bakso', 'mie', 'soto', 'nasi', 'mcd', 'kfc', 'gofood', 'grabfood', 'shopeefood', 'makan', 'geprek', 'sate', 'solaria', 'hokben'],
    'transport': <String>['grab', 'gojek', 'maxim', 'bluebird', 'mrt', 'transjakarta', 'krl', 'kai', 'parkir', 'bensin', 'pertamina', 'shell', 'spbu', 'tol', 'goride', 'gocar', 'grabcar'],
    'tagihan': <String>['pln', 'pdam', 'telkom', 'indihome', 'biznet', 'listrik', 'air', 'pulsa', 'paket data', 'telkomsel', 'indosat', 'xl', 'bpjs', 'wifi', 'token'],
    'kesehatan': <String>['apotek', 'kimia farma', 'guardian', 'halodoc', 'rs ', 'rumah sakit', 'klinik', 'dokter', 'obat', 'century'],
    'hiburan': <String>['netflix', 'spotify', 'cinema', 'xxi', 'cgv', 'steam', 'game', 'youtube', 'disney', 'vidio'],
    'belanja': <String>['tokopedia', 'shopee', 'blibli', 'lazada', 'indomaret', 'alfamart', 'uniqlo', 'gramedia', 'superindo', 'hypermart'],
    'liburan': <String>['hotel', 'traveloka', 'tiket', 'airasia', 'garuda', 'citilink', 'lion air', 'airbnb', 'reddoorz'],
  };

  /// Streams all [DraftTransactionStatus.pending] drafts ordered newest first.
  Stream<List<LocalDraftTransaction>> watchPendingDrafts() {
    return (select(localDraftTransactions)
          ..where((t) => t.status.equals(DraftTransactionStatus.pending))
          ..orderBy([
            (t) => OrderingTerm.desc(t.occurredAt),
            (t) => OrderingTerm.desc(t.createdAt),
          ]))
        .watch();
  }

  /// One-shot query for all pending drafts.
  Future<List<LocalDraftTransaction>> getPendingDrafts() {
    return (select(localDraftTransactions)
          ..where((t) => t.status.equals(DraftTransactionStatus.pending))
          ..orderBy([
            (t) => OrderingTerm.desc(t.occurredAt),
            (t) => OrderingTerm.desc(t.createdAt),
          ]))
        .get();
  }

  /// Finds a draft transaction record by UUID.
  Future<LocalDraftTransaction?> getDraftById(String id) {
    return (select(localDraftTransactions)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  /// Heuristic local category matching against active [LocalCategories].
  /// Returns null cleanly if no categories match or none exist.
  Future<String?> suggestCategoryIdForMerchant(String merchant) async {
    final normalizedMerchant = merchant.trim().toLowerCase();
    if (normalizedMerchant.isEmpty) {
      return null;
    }

    final categories = await (select(localCategories)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
    if (categories.isEmpty) {
      return null;
    }

    // Pass 1: match domain keyword buckets against category name + merchant text.
    for (final entry in _keywordBuckets.entries) {
      final hasMerchantHit =
          entry.value.any((token) => normalizedMerchant.contains(token));
      if (!hasMerchantHit) {
        continue;
      }

      for (final category in categories) {
        final categoryName = category.name.toLowerCase();
        if (categoryName.contains(entry.key)) {
          return category.id;
        }
      }
    }

    // Pass 2: direct substring check against active category words.
    for (final category in categories) {
      final tokens = category.name
          .toLowerCase()
          .split(RegExp(r'[^a-z0-9]+'))
          .where((token) => token.length >= 3);
      for (final token in tokens) {
        if (normalizedMerchant.contains(token)) {
          return category.id;
        }
      }
    }

    return null;
  }

  /// Inserts a newly parsed notification draft with 5-second duplicate suppression
  /// on `(sourcePackage, amount, merchant)`.
  /// Returns null when suppressed as a duplicate; never creates outbox entries.
  Future<LocalDraftTransaction?> insertDraftWithDedupe({
    required BigInt amount,
    required String merchant,
    required String sourceBank,
    required String sourcePackage,
    required String transactionType,
    required String rawText,
    required DateTime occurredAt,
    String? id,
    String? suggestedCategoryId,
    DateTime? createdAtOverride,
  }) {
    if (amount <= BigInt.zero) {
      throw const ValidationException('Draft amount must be greater than zero.');
    }

    return transaction<LocalDraftTransaction?>(() async {
      final now = (createdAtOverride ?? DateTime.now()).toUtc();
      final cutoff = now.subtract(_dedupeWindow);
      final normalizedMerchant = merchant.trim();

      final duplicate = await (select(localDraftTransactions)
            ..where(
              (t) =>
                  t.sourcePackage.equals(sourcePackage) &
                  t.amount.equals(amount) &
                  t.merchant.equals(normalizedMerchant) &
                  t.createdAt.isBiggerOrEqualValue(cutoff),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
            ..limit(1))
          .getSingleOrNull();

      if (duplicate != null) {
        return null;
      }

      final resolvedCategoryId = suggestedCategoryId ??
          await suggestCategoryIdForMerchant(normalizedMerchant);
      final draftId = id ?? _uuid.v7();

      final companion = LocalDraftTransactionsCompanion.insert(
        id: draftId,
        amount: amount,
        merchant: normalizedMerchant,
        sourceBank: sourceBank.trim(),
        sourcePackage: sourcePackage.trim(),
        transactionType: Value(transactionType.toUpperCase()),
        rawText: rawText,
        suggestedCategoryId: Value(resolvedCategoryId),
        status: const Value(DraftTransactionStatus.pending),
        occurredAt: occurredAt.toUtc(),
        createdAt: now,
        updatedAt: now,
      );

      await into(localDraftTransactions).insert(companion);
      return getDraftById(draftId);
    });
  }

  /// Atomically approves a pending draft:
  /// 1. Validates draft (`PENDING`) and target active account.
  /// 2. Creates an official [LocalTransactions] record (WITHOUT `rawText`).
  /// 3. Adjusts [LocalAccounts.balance] (`-amount` for EXPENSE, `+amount` for INCOME).
  /// 4. Enqueues account & transaction mutations into [LocalOutboxMutations].
  /// 5. Updates [LocalBudgets.spentAmount] when approving an EXPENSE with category.
  /// 6. Marks the draft row as [DraftTransactionStatus.approved].
  Future<DraftApproveOutcome> approveDraftAtomically({
    required String draftId,
    required String accountId,
    String? categoryId,
    DateTime? nowOverride,
  }) {
    return transaction<DraftApproveOutcome>(() async {
      final draft = await getDraftById(draftId);
      if (draft == null) {
        throw const DatabaseException(
          'Draft transaction not found.',
          code: 'DRAFT_NOT_FOUND',
        );
      }
      if (draft.status != DraftTransactionStatus.pending) {
        throw ValidationException(
          'Draft transaction already processed with status ${draft.status}.',
        );
      }

      final account = await (select(localAccounts)
            ..where((t) => t.id.equals(accountId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      if (account == null) {
        throw const DatabaseException(
          'Target account not found or deleted.',
          code: 'ACCOUNT_NOT_FOUND',
        );
      }

      String? resolvedCategoryId = categoryId ?? draft.suggestedCategoryId;
      if (resolvedCategoryId case final String candidateCategoryId) {
        final category = await (select(localCategories)
              ..where(
                (t) => t.id.equals(candidateCategoryId) & t.deletedAt.isNull(),
              ))
            .getSingleOrNull();
        if (category == null) {
          resolvedCategoryId = null;
        }
      }

      final now = (nowOverride ?? DateTime.now()).toUtc();
      final isIncome = draft.transactionType.toUpperCase() == 'INCOME';
      final normalizedType = isIncome ? 'INCOME' : 'EXPENSE';
      final balanceDelta = isIncome ? draft.amount : -draft.amount;
      final txId = _uuid.v7();

      final txCompanion = LocalTransactionsCompanion.insert(
        id: txId,
        accountId: account.id,
        categoryId: Value(resolvedCategoryId),
        amount: draft.amount,
        currency: Value(account.currency),
        exchangeRateToBase: Value(BigInt.from(1000000)),
        baseAmount: draft.amount,
        type: normalizedType,
        transactionTime: draft.occurredAt,
        note: Value('${draft.sourceBank}: ${draft.merchant}'),
        createdAt: now,
        updatedAt: now,
        isSynced: const Value(false),
      );
      await into(localTransactions).insert(txCompanion);

      final updatedBalance = account.balance + balanceDelta;
      await (update(localAccounts)..where((t) => t.id.equals(account.id)))
          .write(
        LocalAccountsCompanion(
          balance: Value(updatedBalance),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );

      final insertedTx = await (select(localTransactions)
            ..where((t) => t.id.equals(txId)))
          .getSingle();
      final updatedAccount = await (select(localAccounts)
            ..where((t) => t.id.equals(account.id)))
          .getSingle();

      await db.outboxDao.enqueueAccountMutation(
        account: updatedAccount,
        operation: OutboxOperation.update,
      );
      await db.outboxDao.enqueueTransactionMutation(
        transactionRecord: insertedTx,
        operation: OutboxOperation.create,
      );

      if (!isIncome && resolvedCategoryId != null) {
        final dt = draft.occurredAt.toUtc();
        final period =
            '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}';
        await db.budgetDao.addSpentAmount(
          period: period,
          categoryId: resolvedCategoryId,
          delta: draft.amount,
        );
      }

      await (update(localDraftTransactions)..where((t) => t.id.equals(draftId)))
          .write(
        LocalDraftTransactionsCompanion(
          status: const Value(DraftTransactionStatus.approved),
          suggestedCategoryId: Value(resolvedCategoryId),
          updatedAt: Value(now),
        ),
      );

      final updatedDraft = await (select(localDraftTransactions)
            ..where((t) => t.id.equals(draftId)))
          .getSingle();

      return DraftApproveOutcome(
        draft: updatedDraft,
        transactionRecord: insertedTx,
        account: updatedAccount,
      );
    });
  }

  /// Marks a draft as dismissed locally without creating any ledger transaction.
  Future<void> dismissDraft(String draftId, {DateTime? nowOverride}) async {
    final draft = await getDraftById(draftId);
    if (draft == null) {
      throw const DatabaseException(
        'Draft transaction not found.',
        code: 'DRAFT_NOT_FOUND',
      );
    }

    final now = (nowOverride ?? DateTime.now()).toUtc();
    await (update(localDraftTransactions)..where((t) => t.id.equals(draftId)))
        .write(
      LocalDraftTransactionsCompanion(
        status: const Value(DraftTransactionStatus.dismissed),
        updatedAt: Value(now),
      ),
    );
  }
}
