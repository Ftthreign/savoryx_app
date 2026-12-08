import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:savoryx/core/error/exceptions.dart';
import 'package:savoryx/features/sync/data/models/sync_payload_models.dart';

/// Server acknowledgement of `POST /api/v1/accounts/{id}/reconcile`.
@immutable
class ReconcileRemoteResult {
  const ReconcileRemoteResult({
    required this.previousBalance,
    required this.physicalBalance,
    required this.difference,
    required this.isOverAllocated,
    this.adjustmentTransactionId,
  });

  final BigInt previousBalance;
  final BigInt physicalBalance;
  final BigInt difference;
  final bool isOverAllocated;
  final String? adjustmentTransactionId;

  factory ReconcileRemoteResult.fromJson(
    Map<String, dynamic> json, {
    required String currency,
  }) {
    BigInt parse(Object? raw) => FixedPointDecimalCodec.parseCurrencyToMinorUnits(
          '${raw ?? ''}',
          currency: currency,
        );

    final adjustment = json['adjustment_transaction'];
    return ReconcileRemoteResult(
      previousBalance: parse(json['previous_balance']),
      physicalBalance: parse(json['physical_balance']),
      difference: parse(json['difference']),
      isOverAllocated: json['is_over_allocated'] == true,
      adjustmentTransactionId:
          adjustment is Map<String, dynamic> ? adjustment['id'] as String? : null,
    );
  }
}

/// Remote contract for the reconciliation audit endpoint.
abstract interface class ReconciliationRemoteDataSource {
  Future<ReconcileRemoteResult> reconcile({
    required String accountId,
    required BigInt physicalBalance,
    required String currency,
    String notes = '',
  });
}

/// Dio-backed [ReconciliationRemoteDataSource]. Requests are signed (HMAC) and
/// authenticated by the shared Dio security interceptor.
class DioReconciliationRemoteDataSource
    implements ReconciliationRemoteDataSource {
  DioReconciliationRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<ReconcileRemoteResult> reconcile({
    required String accountId,
    required BigInt physicalBalance,
    required String currency,
    String notes = '',
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/v1/accounts/$accountId/reconcile',
        data: <String, dynamic>{
          'physical_balance': FixedPointDecimalCodec.formatCurrencyMinorUnits(
            physicalBalance,
            currency: currency,
          ),
          if (notes.trim().isNotEmpty) 'notes': notes.trim(),
        },
      );
      final body = response.data ?? const <String, dynamic>{};
      final data = body['data'];
      if (data is! Map<String, dynamic>) {
        throw const ServerException('Malformed reconcile response payload.');
      }
      return ReconcileRemoteResult.fromJson(data, currency: currency);
    } on DioException catch (err) {
      final raw = err.response?.data;
      final error = raw is Map<String, dynamic> ? raw['error'] : null;
      if (error is Map<String, dynamic>) {
        throw ServerException(
          (error['message'] as String?) ?? 'Reconciliation request failed.',
          code: error['code'] as String?,
        );
      }
      throw ServerException(err.message ?? 'Reconciliation request failed.');
    }
  }
}
