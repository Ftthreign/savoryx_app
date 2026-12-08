import 'package:savoryx/features/notification_parser/domain/entities/bank_notification_event.dart';

/// Pure domain gateway abstracting native OS notification listener permission and stream access.
abstract class NotificationListenerGateway {
  Future<bool> isNotificationPermissionGranted();

  Future<bool> openNotificationSettings();

  Stream<BankNotificationEvent> watchNotifications();
}
