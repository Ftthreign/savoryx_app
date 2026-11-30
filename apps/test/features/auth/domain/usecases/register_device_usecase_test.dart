import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/network/dio_client.dart';
import 'package:savoryx/core/network/interceptors/sync_security_interceptor.dart';
import 'package:savoryx/core/security/device_credentials_storage.dart';
import 'package:savoryx/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:savoryx/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:savoryx/features/auth/domain/usecases/register_device_usecase.dart';

class _InMemorySecureStore implements KeyValueSecureStore {
  final Map<String, String> _values = <String, String>{};

  @override
  Future<void> write({required String key, required String value}) async {
    _values[key] = value;
  }

  @override
  Future<String?> read({required String key}) async => _values[key];

  @override
  Future<void> delete({required String key}) async => _values.remove(key);
}

class _RegisterDeviceFakeAdapter implements HttpClientAdapter {
  _RegisterDeviceFakeAdapter(this.onFetch);

  final Future<ResponseBody> Function(RequestOptions options) onFetch;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      onFetch(options);

  @override
  void close({bool force = false}) {}
}

void main() {
  group('RegisterDeviceUseCase (Task #179)', () {
    test('registers device bypassing sync auth headers and persists credentials',
        () async {
      final storage = DeviceCredentialsStorage(store: _InMemorySecureStore());
      late RequestOptions capturedOptions;

      final adapter = _RegisterDeviceFakeAdapter((options) async {
        capturedOptions = options;
        return ResponseBody.fromString(
          jsonEncode(<String, dynamic>{
            'data': <String, dynamic>{
              'device_id': '0192d6e2-5b9c-7000-8000-000000000099',
              'token': 'v4.local.bootstrap-token',
              'device_secret': 'bootstrap-secret-hex',
              'expires_at': '2027-01-01T00:00:00Z',
            },
          }),
          201,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      });

      final dioClient = DioClient(
        baseUrl: 'https://api.savoryx.local',
        credentialsStorage: storage,
        httpClientAdapter: adapter,
        enforceHttps: true,
      );
      final remoteDataSource = DioAuthRemoteDataSource(dioClient.dio);
      final repository = AuthRepositoryImpl(
        remoteDataSource: remoteDataSource,
        credentialsStorage: storage,
      );
      final useCase = RegisterDeviceUseCase(repository);

      expect(await useCase.hasCredentials(), isFalse);

      final result = await useCase(
        deviceId: '0192d6e2-5b9c-7000-8000-000000000099',
        deviceName: 'Pixel 8',
        platform: 'android',
        appVersion: '1.0.0',
      );

      expect(result.deviceId, equals('0192d6e2-5b9c-7000-8000-000000000099'));
      expect(result.expiresAt, equals(DateTime.utc(2027, 1, 1)));
      expect(
        capturedOptions.extra[SyncSecurityInterceptor.skipSecurityExtraKey],
        isTrue,
      );
      expect(capturedOptions.headers.containsKey('Authorization'), isFalse);
      expect(capturedOptions.headers.containsKey('X-Signature'), isFalse);

      expect(await useCase.hasCredentials(), isTrue);
      final persisted = await storage.readCredentials();
      expect(persisted?.deviceId, equals('0192d6e2-5b9c-7000-8000-000000000099'));
      expect(persisted?.accessToken, equals('v4.local.bootstrap-token'));
      expect(persisted?.deviceSecret, equals('bootstrap-secret-hex'));
    });
  });
}
