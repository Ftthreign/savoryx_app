import 'package:flutter/services.dart';

/// Platform abstraction for native OS security capabilities (BiometricPrompt,
/// and later FLAG_SECURE window protection) so presentation code remains
/// decoupled from platform channels and trivially testable.
abstract interface class SecurityGateway {
  /// Returns true when the device has biometric hardware with enrolled
  /// credentials available for OS-backed authentication.
  Future<bool> canAuthenticateBiometric();

  /// Prompts the user with the OS biometric dialog. Returns true only when
  /// authentication succeeds; returns false on cancellation, failure, or
  /// unsupported platforms.
  Future<bool> authenticateBiometric({
    required String title,
    required String subtitle,
    String negativeButtonText = 'Gunakan PIN',
  });

  /// Enables or disables OS-level screen capture protection (`FLAG_SECURE` on
  /// Android). Returns true when the platform acknowledged the update.
  Future<bool> setFlagSecure(bool enabled);

  /// Queries whether `FLAG_SECURE` is currently active on the host window.
  Future<bool> isFlagSecureEnabled();
}

/// Production [SecurityGateway] backed by the Android `com.savoryx/security`
/// [MethodChannel]. Safely degrades to `false` on `MissingPluginException`
/// (e.g. desktop, web, or widget tests without platform mocks).
class MethodChannelSecurityGateway implements SecurityGateway {
  const MethodChannelSecurityGateway({
    MethodChannel channel = const MethodChannel(channelName),
  }) : _channel = channel;

  static const String channelName = 'com.savoryx/security';

  final MethodChannel _channel;

  @override
  Future<bool> canAuthenticateBiometric() async {
    try {
      final result =
          await _channel.invokeMethod<bool>('canAuthenticateBiometric');
      return result ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> authenticateBiometric({
    required String title,
    required String subtitle,
    String negativeButtonText = 'Gunakan PIN',
  }) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'authenticateBiometric',
        <String, String>{
          'title': title,
          'subtitle': subtitle,
          'negativeButtonText': negativeButtonText,
        },
      );
      return result ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> setFlagSecure(bool enabled) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'setFlagSecure',
        <String, bool>{'enabled': enabled},
      );
      return result ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> isFlagSecureEnabled() async {
    try {
      final result = await _channel.invokeMethod<bool>('isFlagSecureEnabled');
      return result ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
