import 'package:injectable/injectable.dart';
import 'package:savoryx/core/utils/cost_per_use_calculator.dart';
import 'package:savoryx/features/behavioral/domain/entities/regret_audit_entity.dart';
import 'package:savoryx/features/behavioral/domain/repositories/behavioral_repository.dart';

/// Single-responsibility use case streaming Wants transactions eligible for 14-Day Regret Audit.
@lazySingleton
class WatchDueRegretAuditsUseCase {
  const WatchDueRegretAuditsUseCase(this._repository);

  final BehavioralRepository _repository;

  Stream<List<DueRegretTransactionEntity>> call({DateTime? referenceUtc}) {
    return _repository.watchDueRegretTransactions(referenceUtc: referenceUtc);
  }
}

/// Single-responsibility use case streaming aggregated satisfaction summary from completed audits.
@lazySingleton
class WatchRegretAuditSummaryUseCase {
  const WatchRegretAuditSummaryUseCase(this._repository);

  final BehavioralRepository _repository;

  Stream<RegretAuditSummaryEntity> call() {
    return _repository.watchCompletedRegretAudits().map((records) {
      int satisfied = 0;
      int neutral = 0;
      int regret = 0;
      for (final record in records) {
        switch (record.verdict) {
          case RegretVerdict.satisfied:
            satisfied++;
          case RegretVerdict.neutral:
            neutral++;
          case RegretVerdict.regret:
            regret++;
        }
      }
      final int total = records.length;
      return RegretAuditSummaryEntity(
        totalAudited: total,
        satisfiedCount: satisfied,
        neutralCount: neutral,
        regretCount: regret,
        satisfactionRateBasisPoints:
            CostPerUseCalculator.satisfactionRateBasisPoints(
          satisfiedCount: satisfied,
          totalAuditedCount: total,
        ),
      );
    });
  }
}

/// Single-responsibility use case recording a 14-Day Regret Audit verdict.
@lazySingleton
class SubmitRegretVerdictUseCase {
  const SubmitRegretVerdictUseCase(this._repository);

  final BehavioralRepository _repository;

  Future<RegretAuditRecordEntity> call({
    required String transactionId,
    required RegretVerdict verdict,
    String? reflectionNote,
  }) {
    if (transactionId.trim().isEmpty) {
      throw ArgumentError('Transaction ID cannot be empty.');
    }
    return _repository.submitRegretVerdict(
      transactionId: transactionId,
      verdict: verdict,
      reflectionNote: reflectionNote,
    );
  }
}
