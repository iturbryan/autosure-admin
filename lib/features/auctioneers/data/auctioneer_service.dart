import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';

final auctioneerServiceProvider = Provider<AuctioneerService>((ref) {
  return AuctioneerService(ref.watch(dioProvider));
});

class AuctioneerService {
  final Dio _dio;

  AuctioneerService(this._dio);

  Future<dynamic> getAuctioneers({int page = 0, int size = 20}) async {
    try {
      final response = await _dio.get(
        ApiConstants.adminAuctioneers,
        queryParameters: {'page': page, 'size': size},
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<dynamic> getActiveAuctioneers() async {
    try {
      final response = await _dio.get('${ApiConstants.adminAuctioneers}/active');
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> getAuctioneerById(String id) async {
    try {
      final response = await _dio.get('${ApiConstants.adminAuctioneers}/$id');
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> createAuctioneer(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(ApiConstants.adminAuctioneers, data: data);
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> updateAuctioneer(String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put('${ApiConstants.adminAuctioneers}/$id', data: data);
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> toggleActive(String id) async {
    try {
      final response = await _dio.patch('${ApiConstants.adminAuctioneers}/$id/toggle-active');
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<void> deleteAuctioneer(String id) async {
    try {
      await _dio.delete('${ApiConstants.adminAuctioneers}/$id');
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }
}

