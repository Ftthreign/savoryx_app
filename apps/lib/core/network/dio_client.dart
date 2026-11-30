import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:savoryx/core/network/interceptors/sync_security_interceptor.dart';
import 'package:savoryx/core/security/device_credentials_storage.dart';
import 'package:savoryx/core/security/hmac_signer.dart';

class DioClient {
  DioClient({
    required String baseUrl,
    required DeviceCredentialsStorage credentialsStorage,
    HmacSigner? hmacSigner,
    UtcTimekeeper? timekeeper,
    SyncSecurityInterceptor? securityInterceptor,
    HttpClientAdapter? httpClientAdapter,
    bool enforceHttps = kReleaseMode,
    Duration connectTimeout = const Duration(seconds: 10),
    Duration receiveTimeout = const Duration(seconds: 15),
    Duration sendTimeout = const Duration(seconds: 15),
  }) {
    final trimmedUrl = baseUrl.trim();
    final parsedUri = Uri.tryParse(trimmedUrl);
    if (parsedUri == null || !parsedUri.hasScheme || parsedUri.host.isEmpty) {
      throw ArgumentError.value(baseUrl, 'baseUrl', 'Invalid API base URL');
    }
    if (enforceHttps && parsedUri.scheme.toLowerCase() != 'https') {
      throw ArgumentError.value(
        baseUrl,
        'baseUrl',
        'HTTPS is required for release API connections',
      );
    }

    final effectiveSecurityInterceptor = securityInterceptor ??
        SyncSecurityInterceptor(
          credentialsStorage: credentialsStorage,
          hmacSigner: hmacSigner ?? const HmacSigner(),
          timekeeper: timekeeper ?? UtcTimekeeper(),
        );

    _dio = Dio(
      BaseOptions(
        baseUrl: trimmedUrl,
        connectTimeout: connectTimeout,
        receiveTimeout: receiveTimeout,
        sendTimeout: sendTimeout,
        headers: const <String, String>{
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    if (httpClientAdapter != null) {
      _dio.httpClientAdapter = httpClientAdapter;
    }

    effectiveSecurityInterceptor.retryExecutor =
        (options) => _dio.fetch<dynamic>(options);
    _dio.interceptors.add(effectiveSecurityInterceptor);
  }

  late final Dio _dio;

  Dio get dio => _dio;
}
