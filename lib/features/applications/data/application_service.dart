import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';

final applicationServiceProvider = Provider<ApplicationService>((ref) {
  return ApplicationService(ref.watch(dioProvider));
});

class ApplicationService {
  final Dio _dio;

  ApplicationService(this._dio);

  Future<Map<String, dynamic>> getApplications({
    int page = 0,
    int size = 20,
    String? status,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'size': size,
      };
      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status;
      }
      final response = await _dio.get(
        ApiConstants.adminApplications,
        queryParameters: queryParams,
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> getApplicationById(String id) async {
    try {
      final response = await _dio.get('${ApiConstants.hpApplications}/$id');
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

  Future<Map<String, dynamic>> getFraudChecks(String applicationId) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.fraudChecks}/$applicationId',
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> getRiskAssessment(String applicationId) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.riskAssessment}/$applicationId',
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }
}

