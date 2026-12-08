import 'package:injectable/injectable.dart';
import 'package:savoryx/core/utils/bank_regex_parser.dart';
import 'package:savoryx/features/notification_parser/domain/entities/draft_transaction_entity.dart';
import 'package:savoryx/features/notification_parser/domain/repositories/draft_transaction_repository.dart';

/// Single-responsibility use case saving a parsed offline bank notification into drafts.
@lazySingleton
class SaveParsedDraftUseCase {
  const SaveParsedDraftUseCase(this._repository);

  final DraftTransactionRepository _repository;

  Future<DraftTransactionEntity?> call(ParsedBankNotification parsed) {
    if (parsed.amountMinorUnits <= 0) {
      throw ArgumentError('Parsed notification amount must be positive.');
    }
    if (parsed.sourcePackage.trim().isEmpty) {
      throw ArgumentError('Source package name cannot be empty.');
    }
    return _repository.saveParsedDraft(parsed);
  }
}
