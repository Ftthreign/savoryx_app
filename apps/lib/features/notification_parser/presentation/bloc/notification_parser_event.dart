import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:savoryx/features/notification_parser/domain/entities/bank_notification_event.dart';
import 'package:savoryx/features/notification_parser/domain/entities/draft_transaction_entity.dart';

part 'notification_parser_event.freezed.dart';

@freezed
sealed class NotificationParserEvent with _$NotificationParserEvent {
  const factory NotificationParserEvent.started({
    @Default(false) bool listenNativeStream,
  }) = NotificationParserStarted;

  const factory NotificationParserEvent.notificationReceived(
    BankNotificationEvent event,
  ) = NotificationParserNotificationReceived;

  const factory NotificationParserEvent.draftsUpdated(
    List<DraftTransactionEntity> drafts,
  ) = NotificationParserDraftsUpdated;

  const factory NotificationParserEvent.quickApproveRequested({
    required String draftId,
    required String accountId,
    String? categoryId,
  }) = NotificationParserQuickApproveRequested;

  const factory NotificationParserEvent.dismissRequested(
    String draftId,
  ) = NotificationParserDismissRequested;

  const factory NotificationParserEvent.refreshPermissionRequested() =
      NotificationParserRefreshPermissionRequested;

  const factory NotificationParserEvent.openPermissionSettingsRequested() =
      NotificationParserOpenPermissionSettingsRequested;
}
