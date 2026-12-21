import 'package:freezed_annotation/freezed_annotation.dart';

part 'regret_audit_entity.freezed.dart';

/// User evaluation verdict 14 days after a discretionary (Wants) purchase.
enum RegretVerdict {
  satisfied,
  neutral,
  regret;

  String toDbString() => switch (this) {
        RegretVerdict.satisfied => 'SATISFIED',
        RegretVerdict.neutral => 'NEUTRAL',
        RegretVerdict.regret => 'REGRET',
      };

  String get displayLabel => switch (this) {
        RegretVerdict.satisfied => 'Puas',
        RegretVerdict.neutral => 'Biasa',
        RegretVerdict.regret => 'Menyesal',
      };

  static RegretVerdict fromDbString(String value) =>
      switch (value.toUpperCase()) {
        'SATISFIED' => RegretVerdict.satisfied,
        'NEUTRAL' => RegretVerdict.neutral,
        'REGRET' => RegretVerdict.regret,
        _ => RegretVerdict.neutral,
      };
}

/// Pending Wants transaction awaiting 14-Day Regret Audit evaluation.
@freezed
class DueRegretTransactionEntity with _$DueRegretTransactionEntity {
  const factory DueRegretTransactionEntity({
    required String transactionId,
    required int amountMinorUnits,
    required String currency,
    required String categoryName,
    String? note,
    required DateTime transactionTime,
  }) = _DueRegretTransactionEntity;
}

/// Completed 14-Day Regret Audit verdict record.
@freezed
class RegretAuditRecordEntity with _$RegretAuditRecordEntity {
  const factory RegretAuditRecordEntity({
    required String id,
    required String transactionId,
    required RegretVerdict verdict,
    String? reflectionNote,
    required DateTime auditedAt,
  }) = _RegretAuditRecordEntity;
}

/// Aggregated statistics for the 14-Day Regret Audit module.
@freezed
class RegretAuditSummaryEntity with _$RegretAuditSummaryEntity {
  const factory RegretAuditSummaryEntity({
    required int totalAudited,
    required int satisfiedCount,
    required int neutralCount,
    required int regretCount,
    required int satisfactionRateBasisPoints,
  }) = _RegretAuditSummaryEntity;
}
