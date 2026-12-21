import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:savoryx/features/behavioral/domain/entities/cost_per_use_item_entity.dart';
import 'package:savoryx/features/behavioral/domain/entities/regret_audit_entity.dart';

part 'behavioral_state.freezed.dart';

@freezed
sealed class BehavioralState with _$BehavioralState {
  const BehavioralState._();

  const factory BehavioralState.initial() = BehavioralInitial;

  const factory BehavioralState.loading() = BehavioralLoading;

  const factory BehavioralState.loaded({
    required List<CostPerUseItemEntity> items,
    required List<DueRegretTransactionEntity> dueRegretAudits,
    required RegretAuditSummaryEntity auditSummary,
    String? statusMessage,
  }) = BehavioralLoaded;

  const factory BehavioralState.failure({
    required String message,
    @Default(<CostPerUseItemEntity>[]) List<CostPerUseItemEntity> items,
    @Default(<DueRegretTransactionEntity>[])
    List<DueRegretTransactionEntity> dueRegretAudits,
  }) = BehavioralFailure;
}
