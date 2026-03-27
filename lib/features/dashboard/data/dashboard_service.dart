import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';

final dashboardServiceProvider = Provider<DashboardService>((ref) {
  return DashboardService(ref.watch(dioProvider));
});

class DashboardService {
  final Dio _dio;

  DashboardService(this._dio);

  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      // Aggregate stats from multiple endpoints
      final results = await Future.wait([
        _dio.get(ApiConstants.adminApplications, queryParameters: {'page': 0, 'size': 1}),
        _dio.get(ApiConstants.adminApplications, queryParameters: {'page': 0, 'size': 1, 'status': 'PENDING_REVIEW'}),
        _dio.get(ApiConstants.adminApplications, queryParameters: {'page': 0, 'size': 1, 'status': 'APPROVED'}),
        _dio.get(ApiConstants.adminApplications, queryParameters: {'page': 0, 'size': 1, 'status': 'REJECTED'}),
      ]);

      int totalToday = _extractTotal(results[0].data);
      int pending = _extractTotal(results[1].data);
      int approved = _extractTotal(results[2].data);
      int rejected = _extractTotal(results[3].data);

      return {
        'success': true,
        'data': {
          'total_applications_today': totalToday,
          'pending_applications': pending,
          'approved_applications': approved,
          'rejected_applications': rejected,
          'active_loans': 0,
          'loans_in_default': 0,
          'approval_rate': totalToday > 0 ? (approved / totalToday * 100) : 0.0,
          'default_rate': 0.0,
        }
      };
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  int _extractTotal(dynamic data) {
    if (data is Map) {
      final d = data['data'];
      if (d is Map) {
        return d['total_elements'] ?? d['totalElements'] ?? 0;
      }
      if (d is List) return d.length;
    }
    return 0;
  }

  Future<Map<String, dynamic>> getRecentApplications() async {
    try {
      final response = await _dio.get(
        ApiConstants.adminApplications,
        queryParameters: {'page': 0, 'size': 5},
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }
}

