import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';

final vehicleServiceProvider = Provider<VehicleService>((ref) {
  return VehicleService(ref.watch(dioProvider));
});

class VehicleService {
  final Dio _dio;

  VehicleService(this._dio);

  Future<Map<String, dynamic>> getVehicles({
    int page = 0,
    int size = 20,
    String sortBy = 'createdAt',
    String sortDir = 'DESC',
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.adminVehicles,
        queryParameters: {
          'page': page,
          'size': size,
          'sortBy': sortBy,
          'sortDir': sortDir,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> getAvailableVehicles() async {
    try {
      final response = await _dio.get(ApiConstants.availableVehicles);
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> getVehicleById(String id) async {
    try {
      final response = await _dio.get('${ApiConstants.adminVehicles}/$id');
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> addVehicle(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(ApiConstants.adminVehicles, data: data);
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> updateVehicle(String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put('${ApiConstants.adminVehicles}/$id', data: data);
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<void> deleteVehicle(String id) async {
    try {
      await _dio.delete('${ApiConstants.adminVehicles}/$id');
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> assignVehicle(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(ApiConstants.vehicleAssign, data: data);
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> importVehicles(List<Map<String, dynamic>> vehicles) async {
    try {
      final response = await _dio.post(
        ApiConstants.vehicleImport,
        data: {'vehicles': vehicles},
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> getMakes() async {
    try {
      final response = await _dio.get(ApiConstants.vehicleMakes);
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> getModels(String makeId) async {
    try {
      final response = await _dio.get('${ApiConstants.vehicleMakes}/$makeId/models');
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> getColors() async {
    try {
      final response = await _dio.get(ApiConstants.vehicleColors);
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> getConditions() async {
    try {
      final response = await _dio.get(ApiConstants.vehicleConditions);
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> getStockSheets() async {
    try {
      final response = await _dio.get(ApiConstants.stockSheets);
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }
}
