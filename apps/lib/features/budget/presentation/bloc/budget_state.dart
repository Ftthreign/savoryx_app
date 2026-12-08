import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:savoryx/features/budget/domain/entities/budget_entity.dart';

part 'budget_state.freezed.dart';

@freezed
sealed class BudgetState with _$BudgetState {
  const BudgetState._();

  const factory BudgetState.initial() = BudgetInitial;

  const factory BudgetState.loading({
    String? period,
    @Default([]) List<BudgetEntity> budgets,
  }) = BudgetLoading;

  const factory BudgetState.loaded({
    required DailyRunwayEntity runway,
    RolloverResultEntity? lastRollover,
  }) = BudgetLoaded;

  const factory BudgetState.failure({
    required String message,
    String? period,
    @Default([]) List<BudgetEntity> budgets,
  }) = BudgetFailure;
}
