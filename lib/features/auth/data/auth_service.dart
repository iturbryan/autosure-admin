import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:autosure_admin/core/constants/api_constants.dart';
import 'package:autosure_admin/core/network/api_client.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref.watch(dioProvider));
});

class AuthService {
  final Dio _dio;

  AuthService(this._dio);

  /// Login with email or phone number + password
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      // Detect if identifier is phone or email
      final isPhone = email.startsWith('+') || RegExp(r'^[0-9]{10,}$').hasMatch(email.replaceAll(' ', ''));

      final data = <String, dynamic>{
        'password': password,
      };

      if (isPhone) {
        data['phone_number'] = email.replaceAll(' ', '');
      } else {
        data['email'] = email;
      }

      final response = await _dio.post(
        ApiConstants.login,
        data: data,
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> refreshToken(String refreshToken) async {
    try {
      final response = await _dio.post(
        ApiConstants.refreshToken,
        data: {'refresh_token': refreshToken},
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post(ApiConstants.logout);
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _dio.get(ApiConstants.customerMe);
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }
}
