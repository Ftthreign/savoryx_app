import 'package:injectable/injectable.dart';
import 'package:savoryx/features/debt/domain/repositories/debt_repository.dart';

/// Single-responsibility use case that validates and persists a Talangan split bill
/// atomically into a personal expense and a lent receivable.
@lazySingleton
class CreateSplitBillUseCase {
  const CreateSplitBillUseCase(this._repository);

  final DebtRepository _repository;

  Future<void> call(SplitBillRequest request) async {
    if (request.accountId.trim().isEmpty) {
      throw ArgumentError('Account ID cannot be empty.');
    }
    if (request.personName.trim().isEmpty) {
      throw ArgumentError('Person name is required for Talangan split.');
    }
    if (request.personalShare < BigInt.zero) {
      throw ArgumentError('Personal share cannot be negative.');
    }
    if (request.talanganAmount <= BigInt.zero) {
      throw ArgumentError(
        'Talangan receivable amount must be greater than zero.',
      );
    }
    return _repository.createSplitBillTransaction(request);
  }
}
