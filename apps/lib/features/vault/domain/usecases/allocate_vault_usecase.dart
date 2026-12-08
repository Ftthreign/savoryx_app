import 'package:injectable/injectable.dart';
import 'package:savoryx/features/vault/domain/entities/vault_entity.dart';
import 'package:savoryx/features/vault/domain/repositories/vault_repository.dart';

@lazySingleton
class AllocateVaultUseCase {
  const AllocateVaultUseCase(this._repository);

  final VaultRepository _repository;

  Future<VaultEntity> call({
    required String vaultId,
    required BigInt amount,
  }) {
    if (vaultId.trim().isEmpty) {
      throw ArgumentError('Vault ID cannot be empty.');
    }
    if (amount <= BigInt.zero) {
      throw ArgumentError('Allocation amount must be greater than zero.');
    }
    return _repository.allocateToVault(vaultId: vaultId, amount: amount);
  }
}
