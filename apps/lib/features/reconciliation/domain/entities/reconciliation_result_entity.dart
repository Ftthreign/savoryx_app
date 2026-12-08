import 'package:freezed_annotation/freezed_annotation.dart';

part 'reconciliation_result_entity.freezed.dart';

/// Immutable domain entity representing a completed physical balance audit.
@freezed
class ReconciliationResultEntity with _$ReconciliationResultEntity {
  const ReconciliationResultEntity._();

  const factory ReconciliationResultEntity({
    required String logId,
    required String accountId,
    required BigInt previousBalance,
    required BigInt physicalBalance,
    required BigInt difference,
    required BigInt totalAllocatedVaults,
    required bool isOverAllocated,
    String? adjustmentTransactionId,
    required DateTime reconciledAt,
  }) = _ReconciliationResultEntity;

  bool get hasAdjustment => adjustmentTransactionId != null;
  bool get isSurplus => difference > BigInt.zero;
  bool get isDeficit => difference < BigInt.zero;
}

/// Immutable audit log entry for historical reconciliation inspections.
@freezed
class ReconciliationLogEntity with _$ReconciliationLogEntity {
  const factory ReconciliationLogEntity({
    required String id,
    required String accountId,
    String? adjustmentTransactionId,
    required BigInt previousBalance,
    required BigInt physicalBalance,
    required BigInt difference,
    required String notes,
    required DateTime reconciledAt,
  }) = _ReconciliationLogEntity;
}
