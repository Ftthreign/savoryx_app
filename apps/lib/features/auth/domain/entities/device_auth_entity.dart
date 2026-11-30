/// Pure domain result returned after registering this device with the sync server.
class DeviceAuthEntity {
  const DeviceAuthEntity({
    required this.deviceId,
    required this.expiresAt,
  });

  final String deviceId;
  final DateTime expiresAt;
}
