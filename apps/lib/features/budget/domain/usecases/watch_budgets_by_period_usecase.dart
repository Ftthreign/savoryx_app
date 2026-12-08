import 'package:injectable/injectable.dart';
import 'package:savoryx/features/budget/domain/entities/budget_entity.dart';
import 'package:savoryx/features/budget/domain/repositories/budget_repository.dart';

/// Single-responsibility use case streaming active category budgets for a YYYY-MM period.
@lazySingleton
class WatchBudgetsByPeriodUseCase {
  const WatchBudgetsByPeriodUseCase(this._repository);

  final BudgetRepository _repository;

  Stream<List<BudgetEntity>> call(String period) {
    return _repository.watchBudgetsByPeriod(period);
  }
}
