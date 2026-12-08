import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:savoryx/features/debt/domain/entities/debt_entity.dart';
import 'package:savoryx/features/debt/domain/repositories/debt_repository.dart';

part 'debt_event.freezed.dart';

@freezed
sealed class DebtEvent with _$DebtEvent {
  const factory DebtEvent.loadDebts({
    @Default(true) bool includeSettled,
  }) = DebtLoadDebts;

  const factory DebtEvent.debtsUpdated(List<DebtEntity> debts) = DebtsUpdated;

  const factory DebtEvent.splitBillCreated(SplitBillRequest request) =
      DebtSplitBillCreated;

  const factory DebtEvent.debtSettled({
    required String debtId,
    required String accountId,
    BigInt? amount,
  }) = DebtSettled;

  const factory DebtEvent.settlementReverted(DebtSettlementReceipt receipt) =
      DebtSettlementReverted;
}
