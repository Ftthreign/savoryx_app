import 'package:dio/dio.dart';
import 'package:savoryx/core/error/exceptions.dart';
import 'package:savoryx/core/network/interceptors/sync_security_interceptor.dart';

/// Wire response returned by `POST /api/v1/auth/register-device`.
class RegisterDeviceResponseModel {
  const RegisterDeviceResponseModel({
    required this.deviceId,
    required this.token,
    required this.deviceSecret,
    required this.expiresAt,
  });

  final String deviceId;
  final String token;
  final String deviceSecret;
  final DateTime expiresAt;

  factory RegisterDeviceResponseModel.fromJson(Map<String, dynamic> json) {
    final payload = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final deviceId = (payload['device_id'] as String? ?? '').trim();
    final token = (payload['token'] as String? ?? '').trim();
    final deviceSecret = (payload['device_secret'] as String? ?? '').trim();
    if (deviceId.isEmpty || token.isEmpty || deviceSecret.isEmpty) {
      throw const ServerException(
        'Incomplete device registration response from server',
        code: 'INVALID_AUTH_RESPONSE',
      );
    }

    final expiresAt =
        DateTime.tryParse(payload['expires_at'] as String? ?? '')?.toUtc() ??
            DateTime.now().toUtc().add(const Duration(days: 30));

    return RegisterDeviceResponseModel(
      deviceId: deviceId,
      token: token,
      deviceSecret: deviceSecret,
      expiresAt: expiresAt,
    );
  }
}

abstract interface class AuthRemoteDataSource {
  Future<RegisterDeviceResponseModel> registerDevice({
    required String deviceId,
    required String deviceName,
    required String platform,
    required String appVersion,
  });
}

class DioAuthRemoteDataSource implements AuthRemoteDataSource {
  DioAuthRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<RegisterDeviceResponseModel> registerDevice({
    required String deviceId,
    required String deviceName,
    required String platform,
    required String appVersion,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/v1/auth/register-device',
        data: <String, dynamic>{
          'device_id': deviceId,
          'device_name': deviceName,
          'platform': platform,
          'app_version': appVersion,
        },
        options: Options(
          extra: const <String, Object?>{
            SyncSecurityInterceptor.skipSecurityExtraKey: true,
          },
        ),
      );
      return RegisterDeviceResponseModel.fromJson(
        response.data ?? const <String, dynamic>{},
      );
    } on ServerException {
      rethrow;
    } on DioException catch (err) {
      final status = err.response?.statusCode;
      String? code;
      final data = err.response?.data;
      if (data is Map && data['error'] is Map) {
        code = (data['error'] as Map)['code']?.toString();
      }
      throw ServerException(
        status != null ? 'HTTP $status' : 'Network error: ${err.type.name}',
        code: code ?? 'AUTH_REGISTER_FAILED',
      );
    }
  }
}
