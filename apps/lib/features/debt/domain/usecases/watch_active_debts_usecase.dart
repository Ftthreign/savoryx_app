import 'package:injectable/injectable.dart';
import 'package:savoryx/features/debt/domain/entities/debt_entity.dart';
import 'package:savoryx/features/debt/domain/repositories/debt_repository.dart';

/// Single-responsibility use case streaming peer debts filtered by optional [type]
/// and [includeSettled] flag.
@lazySingleton
class WatchActiveDebtsUseCase {
  const WatchActiveDebtsUseCase(this._repository);

  final DebtRepository _repository;

  Stream<List<DebtEntity>> call({
    DebtType? type,
    bool includeSettled = false,
  }) {
    return _repository.watchDebts(
      type: type,
      includeSettled: includeSettled,
    );
  }
}
