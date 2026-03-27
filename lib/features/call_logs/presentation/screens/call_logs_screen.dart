import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../data/models/call_log_model.dart';
import '../providers/call_logs_provider.dart';

class CallLogsScreen extends ConsumerStatefulWidget {
  final String? loanId;
  final String? customerId;
  final String? customerName;

  const CallLogsScreen({super.key, this.loanId, this.customerId, this.customerName});

  @override
  ConsumerState<CallLogsScreen> createState() => _CallLogsScreenState();
}

class _CallLogsScreenState extends ConsumerState<CallLogsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(callLogsProvider.notifier).loadCallLogs(
            refresh: true,
            loanId: widget.loanId,
            customerId: widget.customerId,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(callLogsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.customerName != null
            ? 'Calls — ${widget.customerName}'
            : 'Call Logs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref
                .read(callLogsProvider.notifier)
                .refresh(customerId: widget.customerId),
          ),
        ],
      ),
      body: _buildBody(state),
    );
  }

  Widget _buildBody(CallLogsState state) {
    if (state.isLoading && state.callLogs.isEmpty) {
      return const LoadingWidget(message: 'Loading call logs...');
    }
    if (state.errorMessage != null && state.callLogs.isEmpty) {
      return ErrorRetryWidget(
        message: state.errorMessage!,
        onRetry: () => ref
            .read(callLogsProvider.notifier)
            .refresh(customerId: widget.customerId),
      );
    }
    if (state.callLogs.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.phone_missed_outlined,
        title: 'No call logs yet',
        subtitle: 'Call a customer and log it to see records here',
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref
          .read(callLogsProvider.notifier)
          .refresh(customerId: widget.customerId),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
        itemCount: state.callLogs.length,
        itemBuilder: (context, index) =>
            _CallLogCard(log: state.callLogs[index]),
      ),
    );
  }
}

class _CallLogCard extends StatelessWidget {
  final CallLogModel log;

  const _CallLogCard({required this.log});

  @override
  Widget build(BuildContext context) {
    final outcomeColor = _outcomeColor(log.outcome);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: outcomeColor.withValues(alpha: 0.15),
                  child: Icon(
                    _outcomeIcon(log.outcome),
                    color: outcomeColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        log.effectiveCustomerName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        log.phoneNumber ?? 'No number',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: outcomeColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: outcomeColor.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    log.outcome?? '',
                    style: TextStyle(
                      color: outcomeColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                _InfoChip(
                  icon: Icons.timer_outlined,
                  label: log.formattedDuration,
                ),
                const SizedBox(width: 16),
                _InfoChip(
                  icon: Icons.call_outlined,
                  label: 'Outbound Call',
                ),
                const Spacer(),
                if (log.callDate != null)
                  Text(
                    '${log.callDate!} ${log.callTime}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                    ),
                  ),
              ],
            ),
            if (log.feedback != null && log.feedback!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  log.feedback!,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static Color _outcomeColor(String? outcome) {
    switch (outcome?.toUpperCase()) {
      case 'ANSWERED':
        return AppTheme.successColor;
      case 'NO_ANSWER':
        return AppTheme.warningColor;
      case 'BUSY':
        return AppTheme.infoColor;
      case 'FAILED':
      case 'UNREACHABLE':
        return AppTheme.errorColor;
      case 'VOICEMAIL':
        return Colors.purple;
      case 'CALLBACK_REQUESTED':
        return AppTheme.infoColor;
      default:
        return AppTheme.textSecondary;
    }
  }

  static IconData _outcomeIcon(String? outcome) {
    switch (outcome?.toUpperCase()) {
      case 'ANSWERED':
        return Icons.call;
      case 'NO_ANSWER':
        return Icons.phone_missed;
      case 'BUSY':
        return Icons.phone_paused;
      case 'FAILED':
      case 'UNREACHABLE':
        return Icons.phone_disabled;
      case 'VOICEMAIL':
        return Icons.voicemail;
      case 'CALLBACK_REQUESTED':
        return Icons.phone_callback;
      default:
        return Icons.phone_outlined;
    }
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppTheme.textSecondary),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}

