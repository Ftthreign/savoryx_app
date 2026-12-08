import 'package:injectable/injectable.dart';
import 'package:savoryx/features/notification_parser/domain/entities/draft_transaction_entity.dart';
import 'package:savoryx/features/notification_parser/domain/repositories/draft_transaction_repository.dart';

/// Single-responsibility use case streaming all pending notification drafts.
@lazySingleton
class WatchPendingDraftsUseCase {
  const WatchPendingDraftsUseCase(this._repository);

  final DraftTransactionRepository _repository;

  Stream<List<DraftTransactionEntity>> call() {
    return _repository.watchPendingDrafts();
  }
}
