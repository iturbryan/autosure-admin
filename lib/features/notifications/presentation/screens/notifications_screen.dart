import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../data/models/notification_model.dart';
import '../providers/notifications_provider.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(notificationsProvider.notifier).loadNotifications());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(notificationsProvider.notifier).refresh(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showSendNotificationDialog(context),
        icon: const Icon(Icons.send),
        label: const Text('Send Alert'),
      ),
      body: state.isLoading && state.notifications.isEmpty
          ? const LoadingWidget(message: 'Loading notifications...')
          : state.errorMessage != null && state.notifications.isEmpty
              ? ErrorRetryWidget(
                  message: state.errorMessage!,
                  onRetry: () => ref.read(notificationsProvider.notifier).refresh(),
                )
              : state.notifications.isEmpty
                  ? const EmptyStateWidget(
                      icon: Icons.notifications_none,
                      title: 'No notifications',
                      subtitle: 'You\'re all caught up!',
                    )
                  : RefreshIndicator(
                      onRefresh: () => ref.read(notificationsProvider.notifier).refresh(),
                      child: ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: state.notifications.length,
                        itemBuilder: (context, index) {
                          return _NotificationTile(
                            notification: state.notifications[index],
                          );
                        },
                      ),
                    ),
    );
  }

  void _showSendNotificationDialog(BuildContext context) {
    final userIdController = TextEditingController();
    final titleController = TextEditingController();
    final messageController = TextEditingController();
    String selectedChannel = 'PUSH';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Send Alert to Customer'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: userIdController,
                  decoration: InputDecoration(
                    labelText: 'Customer ID *',
                    hintText: 'Enter customer ID',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedChannel,
                  decoration: InputDecoration(
                    labelText: 'Channel',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'PUSH', child: Text('Push Notification')),
                    DropdownMenuItem(value: 'SMS', child: Text('SMS')),
                    DropdownMenuItem(value: 'EMAIL', child: Text('Email')),
                  ],
                  onChanged: (v) => setDialogState(() => selectedChannel = v!),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: 'Title *',
                    hintText: 'e.g. Payment Reminder',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: messageController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Message *',
                    hintText: 'Enter your message...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Quick templates
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Quick Templates:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _TemplateChip(
                      label: 'Payment Reminder',
                      onTap: () {
                        titleController.text = 'Payment Reminder';
                        messageController.text =
                            'Dear customer, your monthly installment is due. Please make your payment to avoid penalties.';
                      },
                    ),
                    _TemplateChip(
                      label: 'Payment Overdue',
                      onTap: () {
                        titleController.text = 'Payment Overdue Warning';
                        messageController.text =
                            'Your payment is overdue. Please make payment immediately to avoid further action on your account.';
                      },
                    ),
                    _TemplateChip(
                      label: 'Document Request',
                      onTap: () {
                        titleController.text = 'Additional Documents Required';
                        messageController.text =
                            'We need additional documents to process your application. Please upload the required documents in the app.';
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                if (userIdController.text.isEmpty ||
                    titleController.text.isEmpty ||
                    messageController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill all required fields')),
                  );
                  return;
                }
                Navigator.pop(ctx);
                final success = await ref
                    .read(notificationsProvider.notifier)
                    .sendNotification(
                      userId: userIdController.text.trim(),
                      title: titleController.text.trim(),
                      message: messageController.text.trim(),
                      channel: selectedChannel,
                    );
                if (success && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Alert sent successfully'),
                      backgroundColor: AppTheme.successColor,
                    ),
                  );
                }
              },
              icon: const Icon(Icons.send),
              label: const Text('Send'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TemplateChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _TemplateChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label, style: const TextStyle(fontSize: 11)),
      onPressed: onTap,
      backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.08),
      side: BorderSide(color: AppTheme.primaryColor.withValues(alpha: 0.2)),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;

  const _NotificationTile({required this.notification});

  @override
  Widget build(BuildContext context) {
    final isRead = notification.isRead ?? false;

    IconData channelIcon;
    Color channelColor;
    switch (notification.channel?.toUpperCase()) {
      case 'SMS':
        channelIcon = Icons.sms;
        channelColor = AppTheme.infoColor;
        break;
      case 'EMAIL':
        channelIcon = Icons.email;
        channelColor = AppTheme.primaryColor;
        break;
      case 'PUSH':
      default:
        channelIcon = Icons.notifications;
        channelColor = AppTheme.secondaryColor;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isRead ? Colors.white : AppTheme.primaryColor.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(12),
        border: isRead
            ? null
            : Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: channelColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(channelIcon, color: channelColor, size: 22),
        ),
        title: Text(
          notification.title ?? 'Notification',
          style: TextStyle(
            fontWeight: isRead ? FontWeight.w500 : FontWeight.w700,
            fontSize: 14,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              notification.message ?? '',
              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  notification.channel?.toUpperCase() ?? 'PUSH',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: channelColor,
                  ),
                ),
                const SizedBox(width: 8),
                if (notification.createdDate != null)
                  Text(
                    Formatters.timeSince(notification.createdDate!),
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppTheme.textHint,
                    ),
                  ),
              ],
            ),
          ],
        ),
        trailing: !isRead
            ? Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppTheme.primaryColor,
                  shape: BoxShape.circle,
                ),
              )
            : null,
      ),
    );
  }
}

