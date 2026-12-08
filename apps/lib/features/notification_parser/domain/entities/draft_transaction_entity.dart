import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:savoryx/core/utils/bank_regex_parser.dart';

part 'draft_transaction_entity.freezed.dart';

/// Lifecycle states for a locally stored banking/QRIS notification draft.
enum DraftStatus {
  pending,
  approved,
  dismissed;

  String toDbString() => switch (this) {
        DraftStatus.pending => 'PENDING',
        DraftStatus.approved => 'APPROVED',
        DraftStatus.dismissed => 'DISMISSED',
      };

  static DraftStatus fromDbString(String value) =>
      switch (value.toUpperCase()) {
        'PENDING' => DraftStatus.pending,
        'APPROVED' => DraftStatus.approved,
        'DISMISSED' => DraftStatus.dismissed,
        _ => DraftStatus.pending,
      };
}

/// Pure domain entity representing a parsed bank/QRIS notification draft
/// stored locally in SQLite awaiting user confirmation.
@freezed
class DraftTransactionEntity with _$DraftTransactionEntity {
  const DraftTransactionEntity._();

  const factory DraftTransactionEntity({
    required String id,
    required int amountMinorUnits,
    required String merchant,
    required String sourceBank,
    required String sourcePackage,
    required ParsedBankTxType transactionType,
    required String rawText,
    String? suggestedCategoryId,
    required DraftStatus status,
    required DateTime occurredAt,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _DraftTransactionEntity;

  bool get isPending => status == DraftStatus.pending;
}
