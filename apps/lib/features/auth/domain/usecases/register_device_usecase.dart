import 'package:savoryx/features/auth/domain/entities/device_auth_entity.dart';
import 'package:savoryx/features/auth/domain/repositories/auth_repository.dart';

/// Single-responsibility use case that registers a device and bootstraps sync credentials.
class RegisterDeviceUseCase {
  const RegisterDeviceUseCase(this._repository);

  final AuthRepository _repository;

  Future<bool> hasCredentials() => _repository.hasRegisteredCredentials();

  Future<DeviceAuthEntity> call({
    required String deviceId,
    required String deviceName,
    required String platform,
    required String appVersion,
  }) {
    if (deviceId.trim().isEmpty) {
      throw ArgumentError.value(deviceId, 'deviceId', 'Must not be empty');
    }
    if (deviceName.trim().isEmpty) {
      throw ArgumentError.value(deviceName, 'deviceName', 'Must not be empty');
    }
    if (platform.trim().isEmpty) {
      throw ArgumentError.value(platform, 'platform', 'Must not be empty');
    }
    if (appVersion.trim().isEmpty) {
      throw ArgumentError.value(appVersion, 'appVersion', 'Must not be empty');
    }

    return _repository.registerDevice(
      deviceId: deviceId.trim(),
      deviceName: deviceName.trim(),
      platform: platform.trim(),
      appVersion: appVersion.trim(),
    );
  }
}
