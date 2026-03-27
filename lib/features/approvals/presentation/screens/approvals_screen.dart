import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../applications/data/models/application_model.dart';
import '../providers/approvals_provider.dart';

class ApprovalsScreen extends ConsumerStatefulWidget {
  const ApprovalsScreen({super.key});

  @override
  ConsumerState<ApprovalsScreen> createState() => _ApprovalsScreenState();
}

class _ApprovalsScreenState extends ConsumerState<ApprovalsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    Future.microtask(() => ref.read(approvalsProvider.notifier).refresh());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(approvalsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Approvals'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(approvalsProvider.notifier).refresh(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.secondaryColor,
          indicatorWeight: 3,
          tabs: [
            Tab(text: 'Pending (${state.pendingApprovals.length})'),
            Tab(text: 'History (${state.approvalHistory.length})'),
          ],
        ),
      ),
      body: state.isLoading && state.pendingApprovals.isEmpty
          ? const LoadingWidget(message: 'Loading approvals...')
          : state.errorMessage != null && state.pendingApprovals.isEmpty
              ? ErrorRetryWidget(
                  message: state.errorMessage!,
                  onRetry: () => ref.read(approvalsProvider.notifier).refresh(),
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _PendingTab(
                      applications: state.pendingApprovals,
                      isLoading: state.isLoading,
                      onRefresh: () => ref.read(approvalsProvider.notifier).refresh(),
                    ),
                    _HistoryTab(
                      applications: state.approvalHistory,
                      isLoading: state.isLoading,
                      onRefresh: () => ref.read(approvalsProvider.notifier).refresh(),
                    ),
                  ],
                ),
    );
  }
}

class _PendingTab extends StatelessWidget {
  final List<ApplicationModel> applications;
  final bool isLoading;
  final VoidCallback onRefresh;

  const _PendingTab({
    required this.applications,
    required this.isLoading,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (applications.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.check_circle_outline,
        title: 'No pending approvals',
        subtitle: 'All applications have been reviewed',
      );
    }

    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: applications.length,
        itemBuilder: (context, index) {
          return _PendingApprovalCard(application: applications[index]);
        },
      ),
    );
  }
}

class _PendingApprovalCard extends ConsumerWidget {
  final ApplicationModel application;

  const _PendingApprovalCard({required this.application});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final riskScore = application.riskScore;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header with risk score
          InkWell(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            onTap: () {
              if (application.id != null) {
                context.push('/applications/${application.id}');
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                        child: Text(
                          Formatters.initials(application.customerName ?? 'NA'),
                          style: const TextStyle(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              application.customerName ?? 'Unknown',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              application.vehicleDescription.isNotEmpty
                                  ? application.vehicleDescription
                                  : 'Vehicle not specified',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (riskScore != null)
                        CircularPercentIndicator(
                          radius: 26,
                          lineWidth: 5,
                          percent: (riskScore / 100).clamp(0.0, 1.0),
                          center: Text(
                            '${riskScore.toInt()}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppHelpers.riskColor(riskScore),
                            ),
                          ),
                          progressColor: AppHelpers.riskColor(riskScore),
                          backgroundColor: AppHelpers.riskColor(riskScore).withValues(alpha: 0.15),
                          circularStrokeCap: CircularStrokeCap.round,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Financial summary
                  Row(
                    children: [
                      if (application.vehiclePrice != null)
                        _InfoTag(
                          icon: Icons.directions_car,
                          label: Formatters.compactCurrency(application.vehiclePrice!),
                        ),
                      if (application.loanAmount != null) ...[
                        const SizedBox(width: 12),
                        _InfoTag(
                          icon: Icons.account_balance,
                          label: Formatters.compactCurrency(application.loanAmount!),
                        ),
                      ],
                      if (application.createdDate != null) ...[
                        const Spacer(),
                        Text(
                          Formatters.timeSince(application.createdDate!),
                          style: const TextStyle(fontSize: 11, color: AppTheme.textHint),
                        ),
                      ],
                    ],
                  ),
                  // Fraud flags
                  if (application.fraudFlags != null && application.fraudFlags!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.warningColor.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.warningColor.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber, size: 16, color: AppTheme.warningColor),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${application.fraudFlags!.length} fraud signal(s) detected',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.warningColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          // Action Buttons
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showDecisionDialog(
                      context,
                      ref,
                      AppConstants.decisionReject,
                      'Reject',
                      AppTheme.errorColor,
                    ),
                    icon: const Icon(Icons.cancel_outlined, size: 16),
                    label: const Text('Reject'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.errorColor,
                      side: const BorderSide(color: AppTheme.errorColor),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showDecisionDialog(
                      context,
                      ref,
                      AppConstants.decisionRequestDocs,
                      'Request Docs',
                      AppTheme.warningColor,
                    ),
                    icon: const Icon(Icons.description_outlined, size: 16),
                    label: const Text('Docs'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.warningColor,
                      side: const BorderSide(color: AppTheme.warningColor),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showDecisionDialog(
                      context,
                      ref,
                      AppConstants.decisionApprove,
                      'Approve',
                      AppTheme.successColor,
                    ),
                    icon: const Icon(Icons.check_circle_outline, size: 16),
                    label: const Text('Approve'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.successColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDecisionDialog(
    BuildContext context,
    WidgetRef ref,
    String decision,
    String title,
    Color color,
  ) {
    final reasonController = TextEditingController();
    final isApproval = decision == AppConstants.decisionApprove;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          '$title Application',
          style: TextStyle(color: color),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Customer: ${application.customerName ?? "Unknown"}',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            if (application.vehicleDescription.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Vehicle: ${application.vehicleDescription}',
                style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: isApproval
                    ? 'Optional: Add approval notes...'
                    : 'Enter reason (required)...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final reason = reasonController.text.trim();
              if (!isApproval && reason.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please provide a reason')),
                );
                return;
              }
              Navigator.pop(ctx);
              if (application.id != null) {
                final success = await ref
                    .read(approvalsProvider.notifier)
                    .makeDecision(
                      applicationId: application.id!,
                      decision: decision,
                      reason: reason.isNotEmpty ? reason : 'Approved by admin',
                    );
                if (success && context.mounted) {
                  AppHelpers.showSnackBar(
                    context,
                    'Application ${decision.toLowerCase()}d successfully',
                  );
                } else if (context.mounted) {
                  AppHelpers.showSnackBar(
                    context,
                    'Failed to process decision',
                    isError: true,
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: color),
            child: Text(title),
          ),
        ],
      ),
    );
  }
}

class _HistoryTab extends StatelessWidget {
  final List<ApplicationModel> applications;
  final bool isLoading;
  final VoidCallback onRefresh;

  const _HistoryTab({
    required this.applications,
    required this.isLoading,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (applications.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.history,
        title: 'No approval history',
        subtitle: 'Approved and rejected applications will appear here',
      );
    }

    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: applications.length,
        itemBuilder: (context, index) {
          return _HistoryCard(application: applications[index]);
        },
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final ApplicationModel application;

  const _HistoryCard({required this.application});

  @override
  Widget build(BuildContext context) {
    final isApproved = application.status == 'APPROVED';
    final statusColor = isApproved ? AppTheme.successColor : AppTheme.errorColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: statusColor.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          if (application.id != null) {
            context.push('/applications/${application.id}');
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isApproved ? Icons.check_circle : Icons.cancel,
                  color: statusColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      application.customerName ?? 'Unknown',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      application.vehicleDescription.isNotEmpty
                          ? application.vehicleDescription
                          : 'N/A',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    if (application.decisionReason != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        application.decisionReason!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textHint,
                          fontStyle: FontStyle.italic,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  StatusBadge(status: application.status ?? 'UNKNOWN'),
                  if (application.decidedAt != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      Formatters.timeSince(DateTime.parse(application.decidedAt!)),
                      style: const TextStyle(fontSize: 10, color: AppTheme.textHint),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoTag extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoTag({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppTheme.textSecondary),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

