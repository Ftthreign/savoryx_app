import 'package:injectable/injectable.dart';
import 'package:savoryx/features/vault/domain/entities/vault_entity.dart';
import 'package:savoryx/features/vault/domain/repositories/vault_repository.dart';

@lazySingleton
class CreateVaultUseCase {
  const CreateVaultUseCase(this._repository);

  final VaultRepository _repository;

  Future<VaultEntity> call(VaultEntity vault) {
    if (vault.id.trim().isEmpty) {
      throw ArgumentError('Vault ID cannot be empty.');
    }
    if (vault.accountId.trim().isEmpty) {
      throw ArgumentError('Account ID cannot be empty.');
    }
    if (vault.name.trim().isEmpty) {
      throw ArgumentError('Vault name cannot be empty.');
    }
    if (vault.currentBalance < BigInt.zero) {
      throw ArgumentError('Initial vault balance cannot be negative.');
    }
    return _repository.createVault(vault);
  }
}
