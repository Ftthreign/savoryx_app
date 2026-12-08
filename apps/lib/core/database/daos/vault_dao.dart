import 'package:drift/drift.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/core/database/daos/outbox_dao.dart';
import 'package:savoryx/core/database/tables/accounts_table.dart';
import 'package:savoryx/core/database/tables/vaults_table.dart';
import 'package:savoryx/core/error/exceptions.dart';

part 'vault_dao.g.dart';

@DriftAccessor(tables: [LocalVaults, LocalAccounts])
class VaultDao extends DatabaseAccessor<AppDatabase> with _$VaultDaoMixin {
  VaultDao(super.db);

  /// Emits a reactive stream of all active (non-deleted) vaults across all accounts.
  Stream<List<LocalVault>> watchAllActiveVaults() {
    return (select(localVaults)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .watch();
  }

  /// Emits a reactive stream of all active (non-deleted) vaults for [accountId].
  Stream<List<LocalVault>> watchVaultsByAccount(String accountId) {
    return (select(localVaults)
          ..where((t) => t.accountId.equals(accountId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .watch();
  }

  /// Retrieves a snapshot of active vaults for [accountId].
  Future<List<LocalVault>> getVaultsByAccount(String accountId) {
    return (select(localVaults)
          ..where((t) => t.accountId.equals(accountId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  /// Retrieves a single vault (active or tombstoned) by [id].
  Future<LocalVault?> getVaultById(String id) {
    return (select(localVaults)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  /// Computes the deterministic sum of active vault balances under [accountId].
  Future<BigInt> getAccountTotalVaultsBalance(String accountId) async {
    final vaults = await getVaultsByAccount(accountId);
    return vaults.fold<BigInt>(
      BigInt.zero,
      (sum, vault) => sum + vault.currentBalance,
    );
  }

  /// Creates a new vault atomically after validating account existence and balance invariant.
  Future<LocalVault> createVault(LocalVaultsCompanion companion) {
    return transaction<LocalVault>(() async {
      final accountId = companion.accountId.value;
      final account = await (select(localAccounts)
            ..where((t) => t.id.equals(accountId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      if (account == null) {
        throw const DatabaseException(
          'Parent account not found or deleted.',
          code: 'ACCOUNT_NOT_FOUND',
        );
      }

      final initialBalance = companion.currentBalance.present
          ? companion.currentBalance.value
          : BigInt.zero;
      if (initialBalance < BigInt.zero) {
        throw const ValidationException(
          'Initial vault balance cannot be negative.',
        );
      }

      if (initialBalance > BigInt.zero) {
        final currentAllocated = await getAccountTotalVaultsBalance(accountId);
        if (currentAllocated + initialBalance > account.balance) {
          throw const ValidationException(
            'Vault allocation exceeds available Safe-to-Spend account balance.',
          );
        }
      }

      await into(localVaults).insert(companion);
      final inserted = await getVaultById(companion.id.value);
      if (inserted == null) {
        throw const DatabaseException(
          'Failed to retrieve created vault.',
          code: 'VAULT_INSERT_FAILED',
        );
      }

      if (!inserted.isSynced) {
        await db.outboxDao.enqueueVaultMutation(
          vault: inserted,
          operation: OutboxOperation.create,
        );
      }
      return inserted;
    });
  }

  /// Updates a vault's balance directly while strictly enforcing SUM(vaults) <= account.balance.
  Future<LocalVault> updateBalance(String vaultId, BigInt newBalance) {
    return transaction<LocalVault>(() async {
      if (newBalance < BigInt.zero) {
        throw const ValidationException('Vault balance cannot be negative.');
      }

      final existing = await getVaultById(vaultId);
      if (existing == null || existing.deletedAt != null) {
        throw const DatabaseException(
          'Vault not found or already deleted.',
          code: 'VAULT_NOT_FOUND',
        );
      }

      final account = await (select(localAccounts)
            ..where(
              (t) => t.id.equals(existing.accountId) & t.deletedAt.isNull(),
            ))
          .getSingleOrNull();
      if (account == null) {
        throw const DatabaseException(
          'Parent account not found or deleted.',
          code: 'ACCOUNT_NOT_FOUND',
        );
      }

      final totalAllocated = await getAccountTotalVaultsBalance(
        existing.accountId,
      );
      final projectedTotal =
          totalAllocated - existing.currentBalance + newBalance;
      if (projectedTotal > account.balance) {
        throw const ValidationException(
          'Total vault allocations cannot exceed physical account balance.',
        );
      }

      final now = DateTime.now().toUtc();
      await (update(localVaults)..where((t) => t.id.equals(vaultId))).write(
        LocalVaultsCompanion(
          currentBalance: Value(newBalance),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );

      final updated = await getVaultById(vaultId);
      if (updated == null) {
        throw const DatabaseException(
          'Failed to reload updated vault.',
          code: 'VAULT_UPDATE_FAILED',
        );
      }

      await db.outboxDao.enqueueVaultMutation(
        vault: updated,
        operation: OutboxOperation.update,
      );
      return updated;
    });
  }

  /// Atomically allocates [amount] from Safe-to-Spend into [vaultId].
  Future<LocalVault> allocateToVault(String vaultId, BigInt amount) {
    if (amount <= BigInt.zero) {
      throw const ValidationException(
        'Allocation amount must be greater than zero.',
      );
    }
    return transaction<LocalVault>(() async {
      final existing = await getVaultById(vaultId);
      if (existing == null || existing.deletedAt != null) {
        throw const DatabaseException(
          'Vault not found or already deleted.',
          code: 'VAULT_NOT_FOUND',
        );
      }
      return updateBalance(vaultId, existing.currentBalance + amount);
    });
  }

  /// Atomically withdraws [amount] from [vaultId] back to Safe-to-Spend.
  Future<LocalVault> withdrawFromVault(String vaultId, BigInt amount) {
    if (amount <= BigInt.zero) {
      throw const ValidationException(
        'Withdrawal amount must be greater than zero.',
      );
    }
    return transaction<LocalVault>(() async {
      final existing = await getVaultById(vaultId);
      if (existing == null || existing.deletedAt != null) {
        throw const DatabaseException(
          'Vault not found or already deleted.',
          code: 'VAULT_NOT_FOUND',
        );
      }
      if (existing.isLocked) {
        throw const ValidationException(
          'Vault is locked and cannot be withdrawn from.',
        );
      }
      if (amount > existing.currentBalance) {
        throw const ValidationException(
          'Withdrawal amount exceeds current vault balance.',
        );
      }
      return updateBalance(vaultId, existing.currentBalance - amount);
    });
  }

  /// Soft-deletes an empty vault using the tombstone pattern.
  Future<void> softDeleteVault(String vaultId) {
    return transaction<void>(() async {
      final existing = await getVaultById(vaultId);
      if (existing == null || existing.deletedAt != null) {
        throw const DatabaseException(
          'Vault not found or already deleted.',
          code: 'VAULT_NOT_FOUND',
        );
      }
      if (existing.currentBalance > BigInt.zero) {
        throw const ValidationException(
          'Cannot delete a vault with a positive balance.',
        );
      }

      final now = DateTime.now().toUtc();
      await (update(localVaults)..where((t) => t.id.equals(vaultId))).write(
        LocalVaultsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );

      final tombstoned = await getVaultById(vaultId);
      if (tombstoned != null) {
        await db.outboxDao.enqueueVaultMutation(
          vault: tombstoned,
          operation: OutboxOperation.delete,
        );
      }
    });
  }
}
