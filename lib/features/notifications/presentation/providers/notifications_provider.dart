import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/notification_service.dart';
import '../../data/models/notification_model.dart';

class NotificationsState {
  final bool isLoading;
  final List<NotificationModel> notifications;
  final String? errorMessage;

  const NotificationsState({
    this.isLoading = false,
    this.notifications = const [],
    this.errorMessage,
  });

  NotificationsState copyWith({
    bool? isLoading,
    List<NotificationModel>? notifications,
    String? errorMessage,
  }) {
    return NotificationsState(
      isLoading: isLoading ?? this.isLoading,
      notifications: notifications ?? this.notifications,
      errorMessage: errorMessage,
    );
  }

  int get unreadCount => notifications.where((n) => n.isRead != true).length;
}

class NotificationsNotifier extends StateNotifier<NotificationsState> {
  final NotificationService _service;

  NotificationsNotifier(this._service) : super(const NotificationsState());

  Future<void> loadNotifications() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final response = await _service.getNotifications();
      List<NotificationModel> notifications = [];
      if (response['data'] != null) {
        final data = response['data'];
        if (data is List) {
          notifications = data
              .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
              .toList();
        } else if (data is Map && data['content'] != null) {
          notifications = (data['content'] as List)
              .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }
      state = state.copyWith(isLoading: false, notifications: notifications);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<bool> sendNotification({
    required String userId,
    required String title,
    required String message,
    String channel = 'PUSH',
  }) async {
    try {
      await _service.sendNotification(
        userId: userId,
        title: title,
        message: message,
        channel: channel,
      );
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<void> refresh() => loadNotifications();
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, NotificationsState>((ref) {
  return NotificationsNotifier(ref.watch(notificationServiceProvider));
});

