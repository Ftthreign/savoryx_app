import 'package:injectable/injectable.dart';
import 'package:savoryx/features/notification_parser/domain/repositories/draft_transaction_repository.dart';

/// Single-responsibility use case promoting a draft into an official transaction atomically.
@lazySingleton
class ApproveDraftTransactionUseCase {
  const ApproveDraftTransactionUseCase(this._repository);

  final DraftTransactionRepository _repository;

  Future<String> call({
    required String draftId,
    required String accountId,
    String? categoryId,
  }) {
    if (draftId.trim().isEmpty) {
      throw ArgumentError('Draft ID cannot be empty.');
    }
    if (accountId.trim().isEmpty) {
      throw ArgumentError('Account ID cannot be empty.');
    }
    return _repository.approveDraft(
      draftId: draftId,
      accountId: accountId,
      categoryId: categoryId,
    );
  }
}
