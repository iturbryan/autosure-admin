import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../data/models/audit_log_model.dart';
import '../providers/audit_provider.dart';

class AuditLogsScreen extends ConsumerStatefulWidget {
  const AuditLogsScreen({super.key});

  @override
  ConsumerState<AuditLogsScreen> createState() => _AuditLogsScreenState();
}

class _AuditLogsScreenState extends ConsumerState<AuditLogsScreen> {
  String? _selectedEventType;

  final _eventTypes = const [
    null,
    'USER_REGISTERED',
    'USER_LOGIN',
    'APPLICATION_SUBMITTED',
    'APPLICATION_APPROVED',
    'APPLICATION_REJECTED',
    'KYC_UPLOADED',
    'KYC_VERIFIED',
    'LOAN_CREATED',
    'PAYMENT_RECEIVED',
    'VEHICLE_ASSIGNED',
    'NOTIFICATION_SENT',
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(auditProvider.notifier).loadAuditLogs(refresh: true));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(auditProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Audit Logs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterSheet(),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(auditProvider.notifier).refresh(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Active Filter Indicator
          if (_selectedEventType != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: AppTheme.primaryColor.withValues(alpha: 0.05),
              child: Row(
                children: [
                  const Icon(Icons.filter_alt, size: 16, color: AppTheme.primaryColor),
                  const SizedBox(width: 8),
                  Text(
                    'Filtered: ${_selectedEventType!.replaceAll('_', ' ')}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      setState(() => _selectedEventType = null);
                      ref.read(auditProvider.notifier).setFilter(null);
                    },
                    child: const Icon(Icons.close, size: 18, color: AppTheme.primaryColor),
                  ),
                ],
              ),
            ),
          // Summary
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: AppTheme.surfaceColor,
            child: Row(
              children: [
                Text(
                  '${state.logs.length} log entries',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary),
                ),
                const Spacer(),
                if (state.isLoading)
                  const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
              ],
            ),
          ),
          // Logs List
          Expanded(
            child: state.isLoading && state.logs.isEmpty
                ? const LoadingWidget(message: 'Loading audit logs...')
                : state.errorMessage != null && state.logs.isEmpty
                    ? ErrorRetryWidget(
                        message: state.errorMessage!,
                        onRetry: () => ref.read(auditProvider.notifier).refresh(),
                      )
                    : state.logs.isEmpty
                        ? const EmptyStateWidget(
                            icon: Icons.history,
                            title: 'No audit logs found',
                            subtitle: 'System activity will be recorded here',
                          )
                        : RefreshIndicator(
                            onRefresh: () => ref.read(auditProvider.notifier).refresh(),
                            child: ListView.builder(
                              padding: const EdgeInsets.all(12),
                              itemCount: state.logs.length + (state.hasMore ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index >= state.logs.length) {
                                  if (state.hasMore && !state.isLoading) {
                                    Future.microtask(() =>
                                        ref.read(auditProvider.notifier).loadAuditLogs());
                                  }
                                  return const Padding(
                                    padding: EdgeInsets.all(16),
                                    child: Center(child: CircularProgressIndicator()),
                                  );
                                }
                                return _AuditLogTile(log: state.logs[index]);
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Filter by Event Type',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _eventTypes.map((type) {
                final isSelected = type == _selectedEventType;
                final label = type?.replaceAll('_', ' ') ?? 'All';
                return FilterChip(
                  selected: isSelected,
                  label: Text(label, style: TextStyle(fontSize: 12, color: isSelected ? Colors.white : AppTheme.textPrimary)),
                  selectedColor: AppTheme.primaryColor,
                  backgroundColor: AppTheme.surfaceColor,
                  checkmarkColor: Colors.white,
                  onSelected: (_) {
                    setState(() => _selectedEventType = type);
                    ref.read(auditProvider.notifier).setFilter(type);
                    Navigator.pop(ctx);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _AuditLogTile extends StatelessWidget {
  final AuditLogModel log;

  const _AuditLogTile({required this.log});

  @override
  Widget build(BuildContext context) {
    final eventColor = _getEventColor(log.eventType);
    final eventIcon = _getEventIcon(log.eventType);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: eventColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(eventIcon, color: eventColor, size: 20),
        ),
        title: Text(
          (log.eventType ?? 'UNKNOWN').replaceAll('_', ' '),
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (log.description != null)
              Text(
                log.description!,
                style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            const SizedBox(height: 2),
            Row(
              children: [
                if (log.actorName != null) ...[
                  Icon(Icons.person_outline, size: 12, color: AppTheme.textHint),
                  const SizedBox(width: 3),
                  Text(
                    log.actorName!,
                    style: const TextStyle(fontSize: 11, color: AppTheme.textHint),
                  ),
                  const SizedBox(width: 10),
                ],
                if (log.createdDate != null) ...[
                  Icon(Icons.schedule, size: 12, color: AppTheme.textHint),
                  const SizedBox(width: 3),
                  Text(
                    Formatters.timeSince(log.createdDate!),
                    style: const TextStyle(fontSize: 11, color: AppTheme.textHint),
                  ),
                ],
              ],
            ),
          ],
        ),
        children: [
          const Divider(),
          const SizedBox(height: 4),
          if (log.actorId != null)
            _DetailRow(label: 'Actor ID', value: log.actorId!),
          if (log.actorRole != null)
            _DetailRow(label: 'Role', value: log.actorRole!.replaceAll('_', ' ')),
          if (log.entityType != null)
            _DetailRow(label: 'Entity Type', value: log.entityType!),
          if (log.entityId != null)
            _DetailRow(label: 'Entity ID', value: log.entityId!),
          if (log.ipAddress != null)
            _DetailRow(label: 'IP Address', value: log.ipAddress!),
          if (log.createdDate != null)
            _DetailRow(label: 'Timestamp', value: Formatters.dateTime(log.createdDate!)),
          if (log.metadata != null && log.metadata!.isNotEmpty) ...[
            const SizedBox(height: 4),
            const Text('Metadata:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            ...log.metadata!.entries.map((e) => _DetailRow(
                  label: e.key.replaceAll('_', ' '),
                  value: e.value.toString(),
                )),
          ],
        ],
      ),
    );
  }

  Color _getEventColor(String? eventType) {
    if (eventType == null) return AppTheme.textSecondary;
    if (eventType.contains('REGISTER') || eventType.contains('CREATED')) return AppTheme.infoColor;
    if (eventType.contains('LOGIN')) return AppTheme.primaryColor;
    if (eventType.contains('APPROVED') || eventType.contains('VERIFIED')) return AppTheme.successColor;
    if (eventType.contains('REJECTED') || eventType.contains('FAILED')) return AppTheme.errorColor;
    if (eventType.contains('SUBMITTED') || eventType.contains('UPLOADED')) return AppTheme.warningColor;
    if (eventType.contains('PAYMENT')) return AppTheme.successColor;
    if (eventType.contains('NOTIFICATION')) return AppTheme.secondaryColor;
    return AppTheme.textSecondary;
  }

  IconData _getEventIcon(String? eventType) {
    if (eventType == null) return Icons.info_outline;
    if (eventType.contains('REGISTER')) return Icons.person_add;
    if (eventType.contains('LOGIN')) return Icons.login;
    if (eventType.contains('APPLICATION')) return Icons.description;
    if (eventType.contains('APPROVED')) return Icons.check_circle;
    if (eventType.contains('REJECTED')) return Icons.cancel;
    if (eventType.contains('KYC')) return Icons.badge;
    if (eventType.contains('LOAN')) return Icons.account_balance;
    if (eventType.contains('PAYMENT')) return Icons.payments;
    if (eventType.contains('VEHICLE')) return Icons.directions_car;
    if (eventType.contains('NOTIFICATION')) return Icons.notifications;
    return Icons.history;
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

