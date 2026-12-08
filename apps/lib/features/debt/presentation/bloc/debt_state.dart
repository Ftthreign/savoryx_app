import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:savoryx/features/debt/domain/entities/debt_entity.dart';
import 'package:savoryx/features/debt/domain/repositories/debt_repository.dart';

part 'debt_state.freezed.dart';

@freezed
sealed class DebtState with _$DebtState {
  const DebtState._();

  const factory DebtState.initial() = DebtInitial;

  const factory DebtState.loading({
    @Default([]) List<DebtEntity> debts,
  }) = DebtLoading;

  const factory DebtState.loaded({
    required List<DebtEntity> debts,
    required BigInt totalActiveLent,
    required BigInt totalActiveBorrowed,
    DebtSettlementReceipt? lastSettlementReceipt,
  }) = DebtLoaded;

  const factory DebtState.failure({
    required String message,
    @Default([]) List<DebtEntity> debts,
    BigInt? totalActiveLent,
    BigInt? totalActiveBorrowed,
  }) = DebtFailure;
}
