import 'package:savoryx/features/auth/domain/entities/device_auth_entity.dart';

/// Pure domain contract for device registration and credential bootstrap.
abstract interface class AuthRepository {
  Future<bool> hasRegisteredCredentials();

  Future<DeviceAuthEntity> registerDevice({
    required String deviceId,
    required String deviceName,
    required String platform,
    required String appVersion,
  });
}
