import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:savoryx/features/budget/domain/entities/budget_entity.dart';

part 'budget_event.freezed.dart';

@freezed
sealed class BudgetEvent with _$BudgetEvent {
  const factory BudgetEvent.loadPeriod({
    required String period,
    DateTime? referenceDate,
  }) = BudgetLoadPeriod;

  const factory BudgetEvent.budgetsUpdated(List<BudgetEntity> budgets) =
      BudgetsUpdated;

  const factory BudgetEvent.upsertRequested(BudgetEntity budget) =
      BudgetUpsertRequested;

  const factory BudgetEvent.applyRolloverRequested({
    required String targetPeriod,
    String? priorPeriod,
    BigInt? maxSurplusCarryForward,
  }) = BudgetApplyRolloverRequested;
}
