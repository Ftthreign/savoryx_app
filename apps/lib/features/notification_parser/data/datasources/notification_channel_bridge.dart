import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:savoryx/features/notification_parser/domain/entities/bank_notification_event.dart';
import 'package:savoryx/features/notification_parser/domain/repositories/notification_listener_gateway.dart';

/// Contract bridging Android NotificationListenerService permission and live events to Dart.
abstract class NotificationChannelBridge implements NotificationListenerGateway {}

@LazySingleton(as: NotificationListenerGateway)
class NotificationChannelBridgeImpl implements NotificationChannelBridge {
  const NotificationChannelBridgeImpl()
      : _methodChannel = const MethodChannel(methodChannelName),
        _eventChannel = const EventChannel(eventChannelName);

  @visibleForTesting
  const NotificationChannelBridgeImpl.withChannels({
    required MethodChannel methodChannel,
    required EventChannel eventChannel,
  })  : _methodChannel = methodChannel,
        _eventChannel = eventChannel;

  static const String methodChannelName = 'com.savoryx/notification_service';
  static const String eventChannelName = 'com.savoryx/notification_events';

  final MethodChannel _methodChannel;
  final EventChannel _eventChannel;

  @override
  Future<bool> isNotificationPermissionGranted() async {
    try {
      final bool? granted = await _methodChannel.invokeMethod<bool>(
        'isNotificationPermissionGranted',
      );
      return granted ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> openNotificationSettings() async {
    try {
      final bool? opened = await _methodChannel.invokeMethod<bool>(
        'openNotificationSettings',
      );
      return opened ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Stream<BankNotificationEvent> watchNotifications() {
    try {
      return _eventChannel.receiveBroadcastStream().transform<BankNotificationEvent>(
        StreamTransformer<dynamic, BankNotificationEvent>.fromHandlers(
          handleData: (dynamic event, EventSink<BankNotificationEvent> sink) {
            final BankNotificationEvent? parsed =
                BankNotificationEvent.tryFromChannelEvent(event);
            if (parsed != null) {
              sink.add(parsed);
            }
          },
          handleError: (Object error, StackTrace stackTrace,
              EventSink<BankNotificationEvent> sink) {
            // Gracefully suppress missing native plugin errors on non-Android hosts.
            if (error is MissingPluginException) {
              return;
            }
            sink.addError(error, stackTrace);
          },
        ),
      );
    } on MissingPluginException {
      return const Stream<BankNotificationEvent>.empty();
    }
  }
}
