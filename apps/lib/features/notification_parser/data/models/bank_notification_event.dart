import 'package:freezed_annotation/freezed_annotation.dart';

part 'bank_notification_event.freezed.dart';

/// Immutable raw notification payload streamed from Android's [BankNotificationService].
/// Stays strictly offline inside the local isolate (never sent over network).
@freezed
class BankNotificationEvent with _$BankNotificationEvent {
  const factory BankNotificationEvent({
    required String packageName,
    required String title,
    required String text,
    required int postTimeMs,
  }) = _BankNotificationEvent;

  const BankNotificationEvent._();

  /// Safely decodes a native EventChannel map without bang `!` operators.
  static BankNotificationEvent? tryFromChannelEvent(Object? rawEvent) {
    if (rawEvent is! Map<Object?, Object?>) {
      return null;
    }

    final Object? rawPkg = rawEvent['packageName'];
    final Object? rawText = rawEvent['text'];
    if (rawPkg is! String || rawPkg.trim().isEmpty) {
      return null;
    }
    if (rawText is! String || rawText.trim().isEmpty) {
      return null;
    }

    final String title = switch (rawEvent['title']) {
      final String t => t,
      _ => '',
    };

    final int postTimeMs = switch (rawEvent['postTime']) {
      final int ms => ms,
      final num n => n.toInt(),
      _ => DateTime.now().toUtc().millisecondsSinceEpoch,
    };

    return BankNotificationEvent(
      packageName: rawPkg.trim(),
      title: title,
      text: rawText,
      postTimeMs: postTimeMs,
    );
  }

  DateTime get occurredAt =>
      DateTime.fromMillisecondsSinceEpoch(postTimeMs, isUtc: true);
}
