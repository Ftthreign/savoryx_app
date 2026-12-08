import 'package:savoryx/features/vault/domain/entities/vault_entity.dart';

abstract interface class VaultRepository {
  Stream<List<VaultEntity>> watchAllActiveVaults();

  Stream<List<VaultEntity>> watchVaultsByAccount(String accountId);

  Future<List<VaultEntity>> getVaultsByAccount(String accountId);

  Future<BigInt> getTotalBalanceByAccount(String accountId);

  Future<VaultEntity> createVault(VaultEntity vault);

  Future<VaultEntity> allocateToVault({
    required String vaultId,
    required BigInt amount,
  });

  Future<VaultEntity> withdrawFromVault({
    required String vaultId,
    required BigInt amount,
  });

  Future<void> deleteVault(String vaultId);
}
