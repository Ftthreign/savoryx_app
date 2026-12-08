import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:savoryx/features/notification_parser/domain/entities/draft_transaction_entity.dart';

part 'notification_parser_state.freezed.dart';

@freezed
sealed class NotificationParserState with _$NotificationParserState {
  const NotificationParserState._();

  const factory NotificationParserState.initial() = NotificationParserInitial;

  const factory NotificationParserState.loading({
    @Default(<DraftTransactionEntity>[]) List<DraftTransactionEntity> drafts,
  }) = NotificationParserLoading;

  const factory NotificationParserState.loaded({
    required List<DraftTransactionEntity> drafts,
    @Default(false) bool hasNotificationPermission,
    @Default(false) bool isSubmitting,
    String? lastApprovedTxId,
    String? statusMessage,
  }) = NotificationParserLoaded;

  const factory NotificationParserState.failure({
    required String message,
    @Default(<DraftTransactionEntity>[]) List<DraftTransactionEntity> drafts,
    @Default(false) bool hasNotificationPermission,
  }) = NotificationParserFailure;
}
