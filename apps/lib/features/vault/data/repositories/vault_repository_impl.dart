import 'package:injectable/injectable.dart';
import 'package:savoryx/features/vault/data/datasources/vault_local_datasource.dart';
import 'package:savoryx/features/vault/domain/entities/vault_entity.dart';
import 'package:savoryx/features/vault/domain/repositories/vault_repository.dart';

@LazySingleton(as: VaultRepository)
class VaultRepositoryImpl implements VaultRepository {
  VaultRepositoryImpl(this._localDataSource);

  final VaultLocalDataSource _localDataSource;

  @override
  Stream<List<VaultEntity>> watchAllActiveVaults() {
    return _localDataSource.watchAllActiveVaults();
  }

  @override
  Stream<List<VaultEntity>> watchVaultsByAccount(String accountId) {
    return _localDataSource.watchVaultsByAccount(accountId);
  }

  @override
  Future<List<VaultEntity>> getVaultsByAccount(String accountId) {
    return _localDataSource.getVaultsByAccount(accountId);
  }

  @override
  Future<BigInt> getTotalBalanceByAccount(String accountId) {
    return _localDataSource.getTotalBalanceByAccount(accountId);
  }

  @override
  Future<VaultEntity> createVault(VaultEntity vault) {
    return _localDataSource.createVault(vault);
  }

  @override
  Future<VaultEntity> allocateToVault({
    required String vaultId,
    required BigInt amount,
  }) {
    return _localDataSource.allocateToVault(vaultId: vaultId, amount: amount);
  }

  @override
  Future<VaultEntity> withdrawFromVault({
    required String vaultId,
    required BigInt amount,
  }) {
    return _localDataSource.withdrawFromVault(vaultId: vaultId, amount: amount);
  }

  @override
  Future<void> deleteVault(String vaultId) {
    return _localDataSource.deleteVault(vaultId);
  }
}
