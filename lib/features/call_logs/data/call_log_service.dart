import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';

final callLogServiceProvider = Provider<CallLogService>((ref) {
  return CallLogService(ref.watch(dioProvider));
});

class CallLogService {
  final Dio _dio;

  CallLogService(this._dio);

  Future<dynamic> getCallLogs({
    int page = 0,
    int size = 20,
    String? customerId,
  }) async {
    try {
      final params = <String, dynamic>{
        'page': page,
        'size': size,
      };
      if (customerId != null) params['customer_id'] = customerId;

      final response = await _dio.get(
        ApiConstants.callLogs,
        queryParameters: params,
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> createCallLog(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(ApiConstants.callLogs, data: data);
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> getCallLogById(String id) async {
    try {
      final response = await _dio.get('${ApiConstants.callLogs}/$id');
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<dynamic> getCallLogsByCustomer(String customerId, {
    int page = 0,
    int size = 20,
  }) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.callLogs}/customer/$customerId',
        queryParameters: {'page': page, 'size': size},
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }
  Future<dynamic> getCallLogsByLoan(String loanId, {
    int page = 0,
    int size = 20,
  }) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.callLogs}/loan/$loanId/paged',
        queryParameters: {'page': page, 'size': size},
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }
}

