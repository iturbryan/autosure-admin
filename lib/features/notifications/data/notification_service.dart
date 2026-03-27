import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(ref.watch(dioProvider));
});

class NotificationService {
  final Dio _dio;

  NotificationService(this._dio);

  Future<Map<String, dynamic>> getNotifications({
    int page = 0,
    int size = 20,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.notifications,
        queryParameters: {'page': page, 'size': size},
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> registerFcmToken({
    required String fcmToken,
    required String deviceType,
    required String deviceId,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.notificationDevices,
        data: {
          'fcm_token': fcmToken,
          'device_type': deviceType,
          'device_id': deviceId,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<void> unregisterFcmToken(String fcmToken) async {
    try {
      await _dio.delete('${ApiConstants.notificationDevices}/$fcmToken');
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> sendNotification({
    required String userId,
    required String title,
    required String message,
    String channel = 'PUSH',
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.notifications,
        data: {
          'user_id': userId,
          'title': title,
          'message': message,
          'channel': channel,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }
}

