import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:savoryx/features/account/domain/entities/account_entity.dart';
import 'package:savoryx/features/vault/domain/entities/vault_entity.dart';

part 'vault_event.freezed.dart';

@freezed
sealed class VaultEvent with _$VaultEvent {
  const factory VaultEvent.loadAccountVaults(String accountId) =
      VaultLoadAccountVaults;

  const factory VaultEvent.vaultsUpdated(List<VaultEntity> vaults) =
      VaultsUpdated;

  const factory VaultEvent.accountsUpdated(List<AccountEntity> accounts) =
      VaultAccountsUpdated;

  const factory VaultEvent.created({
    required String accountId,
    required String name,
    BigInt? targetAmount,
    BigInt? initialBalance,
    DateTime? targetDate,
    @Default('vault') String icon,
    @Default('#8DB355') String colorHex,
    @Default(false) bool isLocked,
  }) = VaultCreated;

  const factory VaultEvent.fundsAllocated({
    required String vaultId,
    required BigInt amount,
  }) = VaultFundsAllocated;

  const factory VaultEvent.fundsWithdrawn({
    required String vaultId,
    required BigInt amount,
  }) = VaultFundsWithdrawn;

  const factory VaultEvent.deleted(String vaultId) = VaultDeleted;
}
