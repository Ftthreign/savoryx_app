import 'package:savoryx/core/security/device_credentials_storage.dart';
import 'package:savoryx/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:savoryx/features/auth/domain/entities/device_auth_entity.dart';
import 'package:savoryx/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required DeviceCredentialsStorage credentialsStorage,
  })  : _remoteDataSource = remoteDataSource,
        _credentialsStorage = credentialsStorage;

  final AuthRemoteDataSource _remoteDataSource;
  final DeviceCredentialsStorage _credentialsStorage;

  @override
  Future<bool> hasRegisteredCredentials() async {
    final creds = await _credentialsStorage.readCredentials();
    return creds != null && creds.isComplete;
  }

  @override
  Future<DeviceAuthEntity> registerDevice({
    required String deviceId,
    required String deviceName,
    required String platform,
    required String appVersion,
  }) async {
    final result = await _remoteDataSource.registerDevice(
      deviceId: deviceId,
      deviceName: deviceName,
      platform: platform,
      appVersion: appVersion,
    );

    await _credentialsStorage.saveCredentials(
      deviceId: result.deviceId,
      deviceSecret: result.deviceSecret,
      accessToken: result.token,
    );

    return DeviceAuthEntity(
      deviceId: result.deviceId,
      expiresAt: result.expiresAt,
    );
  }
}
