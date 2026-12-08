import 'package:injectable/injectable.dart';
import 'package:savoryx/features/vault/domain/repositories/vault_repository.dart';

@lazySingleton
class DeleteVaultUseCase {
  const DeleteVaultUseCase(this._repository);

  final VaultRepository _repository;

  Future<void> call(String vaultId) {
    if (vaultId.trim().isEmpty) {
      throw ArgumentError('Vault ID cannot be empty.');
    }
    return _repository.deleteVault(vaultId);
  }
}
