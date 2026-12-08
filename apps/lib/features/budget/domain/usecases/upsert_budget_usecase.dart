import 'package:injectable/injectable.dart';
import 'package:savoryx/features/budget/domain/entities/budget_entity.dart';
import 'package:savoryx/features/budget/domain/repositories/budget_repository.dart';

/// Single-responsibility use case validating and creating/updating a category monthly budget.
@lazySingleton
class UpsertBudgetUseCase {
  const UpsertBudgetUseCase(this._repository);

  final BudgetRepository _repository;

  static final RegExp _periodPattern = RegExp(r'^\d{4}-(0[1-9]|1[0-2])$');

  Future<BudgetEntity> call(BudgetEntity budget) async {
    if (budget.categoryId.trim().isEmpty) {
      throw ArgumentError('Category ID cannot be empty.');
    }
    if (!_periodPattern.hasMatch(budget.period)) {
      throw ArgumentError('Period must match YYYY-MM format: ${budget.period}');
    }
    if (budget.allocatedAmount < BigInt.zero) {
      throw ArgumentError('Allocated budget amount cannot be negative.');
    }
    return _repository.upsertBudget(budget);
  }
}
