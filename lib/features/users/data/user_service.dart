import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';

final userServiceProvider = Provider<UserService>((ref) {
  return UserService(ref.watch(dioProvider));
});

class UserService {
  final Dio _dio;

  UserService(this._dio);

  Future<dynamic> getUsers({
    int page = 0,
    int size = 20,
    String? role,
    String? status,
  }) async {
    try {
      final params = <String, dynamic>{
        'page': page,
        'size': size,
      };
      if (role != null) params['role'] = role;
      if (status != null) params['status'] = status;

      final response = await _dio.get(
        ApiConstants.adminUsers,
        queryParameters: params,
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> getUserById(String id) async {
    try {
      final response = await _dio.get('${ApiConstants.adminUsers}/$id');
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> createUser(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(ApiConstants.adminUsers, data: data);
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> updateUser(String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put('${ApiConstants.adminUsers}/$id', data: data);
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<void> deleteUser(String id) async {
    try {
      await _dio.delete('${ApiConstants.adminUsers}/$id');
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> toggleUserStatus(String id, bool enable) async {
    try {
      final response = await _dio.patch(
        '${ApiConstants.adminUsers}/$id/status',
        data: {'enabled': enable},
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> updateUserRole(String id, String role) async {
    try {
      final response = await _dio.patch(
        '${ApiConstants.adminUsers}/$id/role',
        data: {'role': role},
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> unlockUser(String id) async {
    try {
      final response = await _dio.patch('${ApiConstants.adminUsers}/$id/unlock');
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> resetUserPassword(String id) async {
    try {
      final response = await _dio.post('${ApiConstants.adminUsers}/$id/reset-password');
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<dynamic> getRoles() async {
    try {
      final response = await _dio.get(ApiConstants.adminRoles);
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }
}

