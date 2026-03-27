import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';

final loanServiceProvider = Provider<LoanService>((ref) {
  return LoanService(ref.watch(dioProvider));
});

class LoanService {
  final Dio _dio;

  LoanService(this._dio);

  Future<Map<String, dynamic>> getLoans({
    int page = 0,
    int size = 20,
    String? customerId,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.loans,
        queryParameters: {'page': page, 'size': size},
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> getLoanDetail(String loanId) async {
    try {
      final response = await _dio.get('${ApiConstants.loanDetail}/$loanId');
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> getLoanPayments(String loanId) async {
    try {
      final response = await _dio.get('${ApiConstants.loans}/$loanId/payments');
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }
}

