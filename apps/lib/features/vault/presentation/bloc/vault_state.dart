import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:savoryx/core/utils/balance_segregator.dart';
import 'package:savoryx/features/vault/domain/entities/vault_entity.dart';

part 'vault_state.freezed.dart';

@freezed
sealed class VaultState with _$VaultState {
  const VaultState._();

  const factory VaultState.initial() = VaultInitial;

  const factory VaultState.loading({
    String? accountId,
    @Default([]) List<VaultEntity> vaults,
  }) = VaultLoading;

  const factory VaultState.loaded({
    required String accountId,
    required List<VaultEntity> vaults,
    required BalanceSegregationResult segregation,
  }) = VaultLoaded;

  const factory VaultState.failure({
    required String message,
    String? accountId,
    @Default([]) List<VaultEntity> vaults,
    BalanceSegregationResult? segregation,
  }) = VaultFailure;
}
