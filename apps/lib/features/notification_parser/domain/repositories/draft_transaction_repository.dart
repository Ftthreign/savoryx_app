import 'package:savoryx/core/utils/bank_regex_parser.dart';
import 'package:savoryx/features/notification_parser/domain/entities/draft_transaction_entity.dart';

/// Domain contract managing local-only parsed banking/QRIS notification drafts.
abstract class DraftTransactionRepository {
  /// Continuously observes pending drafts ordered newest first.
  Stream<List<DraftTransactionEntity>> watchPendingDrafts();

  /// Persists a parsed notification locally with duplicate suppression.
  /// Returns null if suppressed as a rapid duplicate notification.
  Future<DraftTransactionEntity?> saveParsedDraft(ParsedBankNotification parsed);

  /// Atomically promotes a pending draft to an official ledger transaction,
  /// updates the selected account balance, queues outbox mutations, and
  /// marks the draft approved. Returns the created transaction ID.
  Future<String> approveDraft({
    required String draftId,
    required String accountId,
    String? categoryId,
  });

  /// Dismisses a draft locally so it no longer appears in the inbox.
  Future<void> dismissDraft(String draftId);
}
