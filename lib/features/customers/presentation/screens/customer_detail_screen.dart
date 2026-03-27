import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../data/models/customer_model.dart';
import '../providers/customers_provider.dart';
import '../../../notifications/presentation/providers/notifications_provider.dart';

class CustomerDetailScreen extends ConsumerWidget {
  final String customerId;

  const CustomerDetailScreen({super.key, required this.customerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(customerDetailProvider(customerId));

    return Scaffold(
      appBar: AppBar(
        title: Text(state.customer?.fullName ?? 'Customer Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref
                .read(customerDetailProvider(customerId).notifier)
                .loadCustomer(customerId),
          ),
          PopupMenuButton<String>(
            onSelected: (action) => _handleAction(context, ref, action),
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'kyc',
                child: ListTile(
                  leading: Icon(Icons.verified_user),
                  title: Text('Review KYC'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'notify',
                child: ListTile(
                  leading: Icon(Icons.notifications_active),
                  title: Text('Send Notification'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: state.isLoading
          ? const LoadingWidget(message: 'Loading customer...')
          : state.errorMessage != null
              ? ErrorRetryWidget(
                  message: state.errorMessage!,
                  onRetry: () => ref
                      .read(customerDetailProvider(customerId).notifier)
                      .loadCustomer(customerId),
                )
              : state.customer == null
                  ? const EmptyStateWidget(
                      icon: Icons.person_off,
                      title: 'Customer not found',
                    )
                  : _buildContent(context, ref, state.customer!),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, CustomerModel customer) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Profile Hero Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  customer.isFullyVerified
                      ? AppTheme.primaryDark
                      : AppTheme.warningColor.withValues(alpha: 0.8),
                  customer.isFullyVerified
                      ? AppTheme.primaryColor
                      : AppTheme.secondaryColor,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: Colors.white24,
                  child: Text(
                    customer.fullName.isNotEmpty
                        ? Formatters.initials(customer.fullName)
                        : '?',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  customer.fullName.isNotEmpty ? customer.fullName : 'Unknown Customer',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  customer.email ?? 'No email',
                  style: const TextStyle(fontSize: 14, color: Colors.white70),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _VerificationChip(
                      label: 'Phone',
                      verified: customer.phoneVerified ?? false,
                    ),
                    const SizedBox(width: 8),
                    _VerificationChip(
                      label: 'Email',
                      verified: customer.emailVerified ?? false,
                    ),
                    const SizedBox(width: 8),
                    _VerificationChip(
                      label: 'KRA',
                      verified: customer.kraVerified ?? false,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                StatusBadge(
                  status: customer.isFullyVerified
                      ? 'VERIFIED'
                      : customer.kycStatus ?? 'PENDING',
                  fontSize: 12,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Personal Information
          _buildSection(
            'Personal Information',
            Icons.person_outline,
            [
              InfoRow(label: 'First Name', value: customer.firstName ?? 'N/A'),
              InfoRow(label: 'Middle Name', value: customer.middleName ?? 'N/A'),
              InfoRow(label: 'Last Name', value: customer.lastName ?? 'N/A'),
              InfoRow(label: 'National ID', value: customer.nationalId ?? 'N/A'),
              InfoRow(label: 'KRA PIN', value: customer.kraPin ?? 'N/A'),
            ],
          ),
          const SizedBox(height: 12),

          // Contact Information
          _buildSection(
            'Contact Information',
            Icons.contact_phone_outlined,
            [
              InfoRow(
                label: 'Phone',
                value: customer.phoneNumber != null
                    ? Formatters.phoneNumber(customer.phoneNumber!)
                    : 'N/A',
              ),
              InfoRow(label: 'Email', value: customer.email ?? 'N/A'),
            ],
          ),
          const SizedBox(height: 12),

          // Verification Status
          _buildSection(
            'Verification Status',
            Icons.verified_user_outlined,
            [
              _VerificationRow(
                label: 'Phone Verification',
                verified: customer.phoneVerified ?? false,
              ),
              _VerificationRow(
                label: 'Email Verification',
                verified: customer.emailVerified ?? false,
              ),
              _VerificationRow(
                label: 'KRA PIN Verification',
                verified: customer.kraVerified ?? false,
              ),
              InfoRow(
                label: 'KYC Status',
                value: customer.kycStatus?.replaceAll('_', ' ') ?? 'PENDING',
                valueColor: AppHelpers.statusColor(customer.kycStatus ?? 'PENDING'),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Account Info
          _buildSection(
            'Account Information',
            Icons.info_outline,
            [
              InfoRow(label: 'Role', value: customer.role?.replaceAll('_', ' ') ?? 'CUSTOMER'),
              InfoRow(
                label: 'Registered',
                value: customer.createdDate != null
                    ? Formatters.dateTime(customer.createdDate!)
                    : 'N/A',
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Quick Actions
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/kyc-review/$customerId'),
                  icon: const Icon(Icons.verified_user, size: 18),
                  label: const Text('Review KYC'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showSendNotificationDialog(context, ref, customer),
                  icon: const Icon(Icons.send, size: 18),
                  label: const Text('Send Alert'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSection(String title, IconData icon, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppTheme.primaryColor),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  void _handleAction(BuildContext context, WidgetRef ref, String action) {
    switch (action) {
      case 'kyc':
        context.push('/kyc-review/$customerId');
        break;
      case 'notify':
        final state = ref.read(customerDetailProvider(customerId));
        if (state.customer != null) {
          _showSendNotificationDialog(context, ref, state.customer!);
        }
        break;
    }
  }

  void _showSendNotificationDialog(
      BuildContext context, WidgetRef ref, CustomerModel customer) {
    final titleController = TextEditingController();
    final messageController = TextEditingController();
    String selectedChannel = 'PUSH';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Send Alert to ${customer.firstName ?? "Customer"}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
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
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Quick Templates:',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ActionChip(
                      label: const Text('Payment Reminder', style: TextStyle(fontSize: 11)),
                      onPressed: () {
                        titleController.text = 'Payment Reminder';
                        messageController.text =
                            'Dear ${customer.firstName ?? "customer"}, your monthly installment is due. Please make your payment to avoid penalties.';
                      },
                    ),
                    ActionChip(
                      label: const Text('Document Request', style: TextStyle(fontSize: 11)),
                      onPressed: () {
                        titleController.text = 'Additional Documents Required';
                        messageController.text =
                            'We need additional documents to process your application. Please upload them in the app.';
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
                if (titleController.text.isEmpty || messageController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill all required fields')),
                  );
                  return;
                }
                Navigator.pop(ctx);
                final success = await ref
                    .read(notificationsProvider.notifier)
                    .sendNotification(
                      userId: customer.id ?? customerId,
                      title: titleController.text.trim(),
                      message: messageController.text.trim(),
                      channel: selectedChannel,
                    );
                if (success && context.mounted) {
                  AppHelpers.showSnackBar(context, 'Alert sent successfully');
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

class _VerificationChip extends StatelessWidget {
  final String label;
  final bool verified;

  const _VerificationChip({required this.label, required this.verified});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: verified ? Colors.white24 : Colors.black12,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            verified ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 14,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

class _VerificationRow extends StatelessWidget {
  final String label;
  final bool verified;

  const _VerificationRow({required this.label, required this.verified});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(
            verified ? Icons.check_circle : Icons.radio_button_unchecked,
            color: verified ? AppTheme.successColor : AppTheme.textHint,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: verified ? AppTheme.textPrimary : AppTheme.textSecondary,
                fontWeight: verified ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ),
          StatusBadge(status: verified ? 'VERIFIED' : 'PENDING'),
        ],
      ),
    );
  }
}
