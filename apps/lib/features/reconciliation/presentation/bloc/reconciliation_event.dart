import 'package:freezed_annotation/freezed_annotation.dart';

part 'reconciliation_event.freezed.dart';

@freezed
sealed class ReconciliationEvent with _$ReconciliationEvent {
  const factory ReconciliationEvent.submitted({
    required String accountId,
    required BigInt physicalBalance,
    @Default('') String notes,
  }) = ReconciliationSubmitted;

  const factory ReconciliationEvent.reset() = ReconciliationReset;
}
