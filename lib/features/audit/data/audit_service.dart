import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';

final auditServiceProvider = Provider<AuditService>((ref) {
  return AuditService(ref.watch(dioProvider));
});

class AuditService {
  final Dio _dio;

  AuditService(this._dio);

  Future<Map<String, dynamic>> getAuditLogs({
    int page = 0,
    int size = 50,
    String? eventType,
    String? actorId,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'size': size,
      };
      if (eventType != null && eventType.isNotEmpty) {
        queryParams['eventType'] = eventType;
      }
      if (actorId != null && actorId.isNotEmpty) {
        queryParams['actorId'] = actorId;
      }
      final response = await _dio.get(
        ApiConstants.audit,
        queryParameters: queryParams,
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }
}

