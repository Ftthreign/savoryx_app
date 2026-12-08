import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:savoryx/features/reconciliation/domain/entities/reconciliation_result_entity.dart';

part 'reconciliation_state.freezed.dart';

@freezed
sealed class ReconciliationState with _$ReconciliationState {
  const ReconciliationState._();

  const factory ReconciliationState.initial() = ReconciliationInitial;

  const factory ReconciliationState.submitting() = ReconciliationSubmitting;

  const factory ReconciliationState.success(
    ReconciliationResultEntity result,
  ) = ReconciliationSuccess;

  const factory ReconciliationState.failure(String message) =
      ReconciliationFailure;
}
