import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:logger/logger.dart';
import '../constants/app_constants.dart';
import '../network/api_client.dart';
import '../../features/notifications/data/notification_service.dart';

final fcmServiceProvider = Provider<FcmService>((ref) {
  return FcmService(ref);
});

class FcmService {
  final Ref _ref;
  final _logger = Logger();
  final _messaging = FirebaseMessaging.instance;

  FcmService(this._ref);

  /// Initialize FCM and request permissions
  Future<void> initialize() async {
    try {
      // Request permission
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      _logger.d('FCM Authorization status: ${settings.authorizationStatus}');

      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {
        // Get the token
        final token = await _messaging.getToken();
        if (token != null) {
          _logger.d('FCM Token: $token');
          await _saveAndRegisterToken(token);
        }

        // Listen for token refresh
        _messaging.onTokenRefresh.listen((newToken) {
          _logger.d('FCM Token refreshed: $newToken');
          _saveAndRegisterToken(newToken);
        });

        // Handle foreground messages
        FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

        // Handle background message taps
        FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageTap);

        // Check if app was opened from a notification
        final initialMessage = await _messaging.getInitialMessage();
        if (initialMessage != null) {
          _handleMessageTap(initialMessage);
        }
      }
    } catch (e) {
      _logger.e('FCM initialization failed: $e');
    }
  }

  Future<void> _saveAndRegisterToken(String token) async {
    try {
      final storage = _ref.read(secureStorageProvider);
      final oldToken = await storage.read(key: AppConstants.fcmTokenKey);

      if (oldToken != token) {
        await storage.write(key: AppConstants.fcmTokenKey, value: token);

        // Register with backend
        try {
          final notificationService = _ref.read(notificationServiceProvider);
          await notificationService.registerFcmToken(
            fcmToken: token,
            deviceType: Platform.isIOS ? 'IOS' : 'ANDROID',
            deviceId: token.substring(0, 20),
          );
          _logger.d('FCM token registered with backend');
        } catch (e) {
          _logger.e('Failed to register FCM token with backend: $e');
        }
      }
    } catch (e) {
      _logger.e('Failed to save FCM token: $e');
    }
  }

  void _handleForegroundMessage(RemoteMessage message) {
    _logger.d('Foreground message: ${message.notification?.title}');
    // The notification will be shown by the system on Android
    // For custom handling, you can show a local notification here
  }

  void _handleMessageTap(RemoteMessage message) {
    _logger.d('Message tap: ${message.data}');
    // Navigate based on notification data
    final type = message.data['type'];
    final entityId = message.data['entity_id'];

    _logger.d('Notification type: $type, entity: $entityId');
    // Navigation will be handled by the router based on deep links
  }

  /// Unregister the current FCM token (called on logout)
  Future<void> unregister() async {
    try {
      final storage = _ref.read(secureStorageProvider);
      final token = await storage.read(key: AppConstants.fcmTokenKey);
      if (token != null) {
        try {
          final notificationService = _ref.read(notificationServiceProvider);
          await notificationService.unregisterFcmToken(token);
        } catch (_) {}
        await storage.delete(key: AppConstants.fcmTokenKey);
      }
    } catch (e) {
      _logger.e('FCM unregister failed: $e');
    }
  }

  /// Subscribe to a topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      _logger.d('Subscribed to topic: $topic');
    } catch (e) {
      _logger.e('Failed to subscribe to topic $topic: $e');
    }
  }

  /// Unsubscribe from a topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      _logger.d('Unsubscribed from topic: $topic');
    } catch (e) {
      _logger.e('Failed to unsubscribe from topic $topic: $e');
    }
  }
}
