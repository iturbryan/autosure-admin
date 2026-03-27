import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';

final kycServiceProvider = Provider<KycService>((ref) {
  return KycService(ref.watch(dioProvider));
});

class KycService {
  final Dio _dio;

  KycService(this._dio);

  Future<Map<String, dynamic>> getKycStatus(String customerId) async {
    try {
      final response = await _dio.get('${ApiConstants.kycStatus}/$customerId');
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> getMyKycStatus() async {
    try {
      final response = await _dio.get(ApiConstants.kycStatus);
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> updateDocumentStatus({
    required String documentId,
    required String status,
    String? reason,
  }) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.kycStatus}/$documentId/verify',
        data: {
          'status': status,
          if (reason != null) 'reason': reason,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }
}

