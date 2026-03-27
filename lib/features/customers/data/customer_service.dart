import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';

final customerServiceProvider = Provider<CustomerService>((ref) {
  return CustomerService(ref.watch(dioProvider));
});

class CustomerService {
  final Dio _dio;

  CustomerService(this._dio);

  Future<Map<String, dynamic>> getCustomers({
    int page = 0,
    int size = 20,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.customers,
        queryParameters: {'page': page, 'size': size},
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> getCustomerById(String customerId) async {
    try {
      final response = await _dio.get('${ApiConstants.customers}/$customerId');
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }
}

