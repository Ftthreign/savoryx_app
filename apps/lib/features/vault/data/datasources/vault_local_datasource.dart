import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/features/vault/domain/entities/vault_entity.dart';

abstract interface class VaultLocalDataSource {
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

@LazySingleton(as: VaultLocalDataSource)
class VaultLocalDataSourceImpl implements VaultLocalDataSource {
  VaultLocalDataSourceImpl(this._db);

  final AppDatabase _db;

  @override
  Stream<List<VaultEntity>> watchAllActiveVaults() {
    return _db.vaultDao
        .watchAllActiveVaults()
        .map((rows) => rows.map(_mapToEntity).toList());
  }

  @override
  Stream<List<VaultEntity>> watchVaultsByAccount(String accountId) {
    return _db.vaultDao
        .watchVaultsByAccount(accountId)
        .map((rows) => rows.map(_mapToEntity).toList());
  }

  @override
  Future<List<VaultEntity>> getVaultsByAccount(String accountId) async {
    final rows = await _db.vaultDao.getVaultsByAccount(accountId);
    return rows.map(_mapToEntity).toList();
  }

  @override
  Future<BigInt> getTotalBalanceByAccount(String accountId) {
    return _db.vaultDao.getAccountTotalVaultsBalance(accountId);
  }

  @override
  Future<VaultEntity> createVault(VaultEntity vault) async {
    final created = await _db.vaultDao.createVault(
      LocalVaultsCompanion.insert(
        id: vault.id,
        accountId: vault.accountId,
        name: vault.name.trim(),
        targetAmount: Value(vault.targetAmount),
        currentBalance: Value(vault.currentBalance),
        targetDate: Value(vault.targetDate),
        icon: Value(vault.icon),
        colorHex: Value(vault.colorHex),
        isLocked: Value(vault.isLocked),
        createdAt: vault.createdAt,
        updatedAt: vault.updatedAt,
        isSynced: Value(vault.isSynced),
      ),
    );
    return _mapToEntity(created);
  }

  @override
  Future<VaultEntity> allocateToVault({
    required String vaultId,
    required BigInt amount,
  }) async {
    final updated = await _db.vaultDao.allocateToVault(vaultId, amount);
    return _mapToEntity(updated);
  }

  @override
  Future<VaultEntity> withdrawFromVault({
    required String vaultId,
    required BigInt amount,
  }) async {
    final updated = await _db.vaultDao.withdrawFromVault(vaultId, amount);
    return _mapToEntity(updated);
  }

  @override
  Future<void> deleteVault(String vaultId) {
    return _db.vaultDao.softDeleteVault(vaultId);
  }

  VaultEntity _mapToEntity(LocalVault row) {
    return VaultEntity(
      id: row.id,
      accountId: row.accountId,
      name: row.name,
      targetAmount: row.targetAmount,
      currentBalance: row.currentBalance,
      targetDate: row.targetDate,
      icon: row.icon,
      colorHex: row.colorHex,
      isLocked: row.isLocked,
      isSynced: row.isSynced,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      deletedAt: row.deletedAt,
    );
  }
}
