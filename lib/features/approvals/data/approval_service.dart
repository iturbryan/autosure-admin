import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';

final approvalServiceProvider = Provider<ApprovalService>((ref) {
  return ApprovalService(ref.watch(dioProvider));
});

class ApprovalService {
  final Dio _dio;

  ApprovalService(this._dio);

  Future<Map<String, dynamic>> getPendingApprovals({
    int page = 0,
    int size = 20,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.adminApplications,
        queryParameters: {
          'page': page,
          'size': size,
          'status': 'PENDING_REVIEW',
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> getApprovalHistory({
    int page = 0,
    int size = 20,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.adminApplications,
        queryParameters: {
          'page': page,
          'size': size,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> makeDecision({
    required String applicationId,
    required String decision,
    required String reason,
  }) async {
    try {
      final response = await _dio.post(
        '${ApiConstants.adminApplications}/$applicationId/decision',
        data: {
          'decision': decision,
          'reason': reason,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }
}

