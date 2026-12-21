import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:savoryx/features/behavioral/domain/entities/cost_per_use_item_entity.dart';
import 'package:savoryx/features/behavioral/domain/entities/regret_audit_entity.dart';

part 'behavioral_event.freezed.dart';

@freezed
sealed class BehavioralEvent with _$BehavioralEvent {
  const factory BehavioralEvent.started({
    DateTime? referenceUtc,
  }) = BehavioralStarted;

  const factory BehavioralEvent.itemsUpdated(
    List<CostPerUseItemEntity> items,
  ) = BehavioralItemsUpdated;

  const factory BehavioralEvent.dueAuditsUpdated(
    List<DueRegretTransactionEntity> dueAudits,
  ) = BehavioralDueAuditsUpdated;

  const factory BehavioralEvent.summaryUpdated(
    RegretAuditSummaryEntity summary,
  ) = BehavioralSummaryUpdated;

  const factory BehavioralEvent.addItemRequested({
    required String itemName,
    required int purchasePriceMinorUnits,
    required DateTime purchasedAt,
  }) = BehavioralAddItemRequested;

  const factory BehavioralEvent.logUsageRequested(
    String itemId,
  ) = BehavioralLogUsageRequested;

  const factory BehavioralEvent.submitVerdictRequested({
    required String transactionId,
    required RegretVerdict verdict,
    String? reflectionNote,
  }) = BehavioralSubmitVerdictRequested;
}
