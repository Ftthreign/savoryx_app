import 'package:injectable/injectable.dart';
import 'package:savoryx/features/vault/domain/entities/vault_entity.dart';
import 'package:savoryx/features/vault/domain/repositories/vault_repository.dart';

@lazySingleton
class WatchVaultsByAccountUseCase {
  const WatchVaultsByAccountUseCase(this._repository);

  final VaultRepository _repository;

  Stream<List<VaultEntity>> call(String accountId) {
    if (accountId.trim().isEmpty) {
      throw ArgumentError('Account ID cannot be empty.');
    }
    return _repository.watchVaultsByAccount(accountId);
  }
}
