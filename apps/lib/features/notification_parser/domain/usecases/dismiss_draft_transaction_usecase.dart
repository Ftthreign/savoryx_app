import 'package:injectable/injectable.dart';
import 'package:savoryx/features/notification_parser/domain/repositories/draft_transaction_repository.dart';

/// Single-responsibility use case dismissing a pending notification draft.
@lazySingleton
class DismissDraftTransactionUseCase {
  const DismissDraftTransactionUseCase(this._repository);

  final DraftTransactionRepository _repository;

  Future<void> call(String draftId) {
    if (draftId.trim().isEmpty) {
      throw ArgumentError('Draft ID cannot be empty.');
    }
    return _repository.dismissDraft(draftId);
  }
}
