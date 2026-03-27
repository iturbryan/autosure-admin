import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../providers/applications_provider.dart';

class ApplicationDetailScreen extends ConsumerWidget {
  final String applicationId;

  const ApplicationDetailScreen({super.key, required this.applicationId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(applicationDetailProvider(applicationId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Application Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref
                .read(applicationDetailProvider(applicationId).notifier)
                .loadApplication(applicationId),
          ),
        ],
      ),
      body: state.isLoading
          ? const LoadingWidget(message: 'Loading application...')
          : state.errorMessage != null
              ? ErrorRetryWidget(
                  message: state.errorMessage!,
                  onRetry: () => ref
                      .read(applicationDetailProvider(applicationId).notifier)
                      .loadApplication(applicationId),
                )
              : state.application == null
                  ? const EmptyStateWidget(
                      icon: Icons.error_outline,
                      title: 'Application not found',
                    )
                  : _buildContent(context, ref, state),
      bottomNavigationBar: state.application != null &&
              (state.application!.status == 'PENDING_REVIEW' ||
                  state.application!.status == 'SUBMITTED' ||
                  state.application!.status == 'UNDER_REVIEW')
          ? _buildDecisionBar(context, ref)
          : null,
    );
  }

  Widget _buildContent(
      BuildContext context, WidgetRef ref, ApplicationDetailState state) {
    final app = state.application!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status Banner
          _StatusBanner(status: app.status ?? 'UNKNOWN'),
          const SizedBox(height: 16),

          // Application Info
          _SectionCard(
            title: 'Application Info',
            icon: Icons.assignment_outlined,
            children: [
              if (app.applicationNumber != null)
                InfoRow(label: 'Application #', value: app.applicationNumber!),
              InfoRow(label: 'Status', value: (app.status ?? 'N/A').replaceAll('_', ' ')),
              if (app.riskLevel != null)
                InfoRow(label: 'Risk Level', value: app.riskLevel!),
              if (app.fraudScore != null)
                InfoRow(
                  label: 'Fraud Score',
                  value: '${(app.fraudScore! * 100).toStringAsFixed(1)}%',
                  valueColor: app.fraudScore! > 0.5
                      ? AppTheme.errorColor
                      : AppTheme.successColor,
                ),
              if (app.createdDate != null)
                InfoRow(label: 'Submitted', value: Formatters.dateTime(app.createdDate!)),
              if (app.updatedDate != null)
                InfoRow(label: 'Last Updated', value: Formatters.dateTime(app.updatedDate!)),
            ],
          ),
          const SizedBox(height: 12),

          // Customer Information
          _SectionCard(
            title: 'Customer Information',
            icon: Icons.person_outline,
            children: [
              InfoRow(label: 'Full Name', value: app.effectiveCustomerName.isNotEmpty ? app.effectiveCustomerName : 'N/A'),
              InfoRow(label: 'National ID', value: app.effectiveNationalId ?? 'N/A'),
              InfoRow(label: 'Phone', value: Formatters.phoneNumber(app.effectiveCustomerPhone ?? 'N/A')),
              InfoRow(label: 'Email', value: app.effectiveCustomerEmail ?? 'N/A'),
              if (app.customerId != null)
                InfoRow(label: 'Customer ID', value: app.customerId!),
            ],
          ),
          const SizedBox(height: 12),

          // Vehicle Information
          _SectionCard(
            title: 'Vehicle Information',
            icon: Icons.directions_car_outlined,
            children: [
              InfoRow(label: 'Vehicle', value: app.vehicleDescription.isNotEmpty ? app.vehicleDescription : 'N/A'),
              if (app.registrationNumber != null)
                InfoRow(label: 'Registration', value: app.registrationNumber!),
              if (app.vehicle?.vinNumber != null)
                InfoRow(label: 'VIN Number', value: app.vehicle!.vinNumber!),
              if (app.vehicle?.engineNumber != null)
                InfoRow(label: 'Engine Number', value: app.vehicle!.engineNumber!),
              if (app.vehicle?.model?.bodyType != null)
                InfoRow(label: 'Body Type', value: app.vehicle!.model!.bodyType!),
              if (app.vehicle?.model?.fuelType != null)
                InfoRow(label: 'Fuel Type', value: app.vehicle!.model!.fuelType!),
              if (app.vehicle?.model?.engineSizeCc != null)
                InfoRow(label: 'Engine Size', value: '${Formatters.number(app.vehicle!.model!.engineSizeCc!)} cc'),
              if (app.vehicle?.model?.turbo != null)
                InfoRow(label: 'Turbo', value: app.vehicle!.model!.turbo! ? 'Yes' : 'No'),
              if (app.vehicleColor != null)
                InfoRow(label: 'Color', value: app.vehicleColor!),
              if (app.vehicleMileage != null)
                InfoRow(label: 'Mileage', value: '${Formatters.number(app.vehicleMileage!)} km'),
              if (app.vehicleCondition != null)
                InfoRow(label: 'Condition', value: app.vehicleCondition!.replaceAll('_', ' ')),
              if (app.vehicle?.make?.country != null)
                InfoRow(label: 'Country of Origin', value: app.vehicle!.make!.country!),
              if (app.vehicleMarketValue != null)
                InfoRow(label: 'Market Value', value: Formatters.currency(app.vehicleMarketValue!)),
              if (app.stockSheetName != null)
                InfoRow(label: 'Stock Sheet', value: app.stockSheetName!),
            ],
          ),
          const SizedBox(height: 12),

          // Finance Information
          _SectionCard(
            title: 'Finance Details',
            icon: Icons.account_balance_outlined,
            children: [
              InfoRow(
                label: 'Vehicle Price',
                value: app.effectiveVehiclePrice != null
                    ? Formatters.currency(app.effectiveVehiclePrice!)
                    : 'N/A',
              ),
              InfoRow(
                label: 'Deposit',
                value: app.depositAmount != null
                    ? Formatters.currency(app.depositAmount!)
                    : 'N/A',
              ),
              InfoRow(
                label: 'Loan Amount',
                value: app.effectiveLoanAmount != null
                    ? Formatters.currency(app.effectiveLoanAmount!)
                    : 'N/A',
                valueColor: AppTheme.primaryColor,
              ),
              InfoRow(
                label: 'Period',
                value: '${app.repaymentPeriodMonths ?? 0} months',
              ),
              if (app.interestRate != null)
                InfoRow(
                  label: 'Interest Rate',
                  value: '${app.interestRate!.toStringAsFixed(1)}%',
                ),
              if (app.monthlyInstallment != null)
                InfoRow(
                  label: 'Monthly Payment',
                  value: Formatters.currency(app.monthlyInstallment!),
                  valueColor: AppTheme.primaryColor,
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Employment Information
          _SectionCard(
            title: 'Employment Information',
            icon: Icons.work_outline,
            children: [
              InfoRow(label: 'Employer', value: app.employer ?? 'N/A'),
              InfoRow(
                label: 'Monthly Income',
                value: app.monthlyIncome != null
                    ? Formatters.currency(app.monthlyIncome!)
                    : 'N/A',
              ),
              InfoRow(
                label: 'Employment Type',
                value: app.employmentType?.replaceAll('_', ' ') ?? 'N/A',
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Assigned Agent & Branch
          if (app.assignedAgent != null || app.branch != null)
            _SectionCard(
              title: 'Assignment Details',
              icon: Icons.assignment_ind_outlined,
              children: [
                if (app.assignedAgentName != null)
                  InfoRow(label: 'Assigned Agent', value: app.assignedAgentName!),
                if (app.assignedAgent?.email != null)
                  InfoRow(label: 'Agent Email', value: app.assignedAgent!.email!),
                if (app.assignedAgent?.role != null)
                  InfoRow(label: 'Agent Role', value: app.assignedAgent!.role!.replaceAll('_', ' ')),
                if (app.branchName != null)
                  InfoRow(label: 'Branch', value: app.branchName!),
                if (app.branch?.address != null)
                  InfoRow(label: 'Branch Address', value: app.branch!.address!),
              ],
            ),
          if (app.assignedAgent != null || app.branch != null)
            const SizedBox(height: 12),

          // Risk Analysis
          _buildRiskSection(state),
          const SizedBox(height: 12),

          // Fraud Signals
          _buildFraudSection(state),
          const SizedBox(height: 12),

          // Status History Timeline
          if (app.statusHistory != null && app.statusHistory!.isNotEmpty) ...[
            _SectionCard(
              title: 'Status History',
              icon: Icons.timeline,
              children: [
                ...app.statusHistory!.reversed.toList().asMap().entries.map((mapEntry) {
                  final idx = mapEntry.key;
                  final entry = mapEntry.value;
                  final isLast = idx == app.statusHistory!.length - 1;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: AppHelpers.statusColor(entry.status ?? ''),
                                shape: BoxShape.circle,
                              ),
                            ),
                            if (!isLast)
                              Container(
                                width: 2,
                                height: 36,
                                color: AppTheme.dividerColor,
                              ),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                (entry.status ?? 'UNKNOWN').replaceAll('_', ' '),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              if (entry.notes != null)
                                Text(
                                  entry.notes!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              if (entry.createdDate != null)
                                Text(
                                  Formatters.dateTime(entry.createdDate!),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textHint,
                                  ),
                                ),
                              if (entry.changedBy != null)
                                Text(
                                  'Changed by: ${entry.changedBy}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textHint,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
            const SizedBox(height: 12),
          ],

          // KYC Documents
          _SectionCard(
            title: 'KYC Documents',
            icon: Icons.description_outlined,
            trailing: TextButton.icon(
              onPressed: () => context.push('/kyc-review/$applicationId'),
              icon: const Icon(Icons.open_in_new, size: 16),
              label: const Text('Review'),
            ),
            children: const [
              InfoRow(label: 'ID Front', value: 'View Document →'),
              InfoRow(label: 'ID Back', value: 'View Document →'),
              InfoRow(label: 'KRA Certificate', value: 'View Document →'),
              InfoRow(label: 'Passport Photo', value: 'View Document →'),
            ],
          ),
          const SizedBox(height: 12),

          // Decision History
          if (app.decidedBy != null)
            _SectionCard(
              title: 'Decision',
              icon: Icons.gavel,
              children: [
                InfoRow(label: 'Decision', value: app.status ?? 'N/A'),
                InfoRow(label: 'Reason', value: app.decisionReason ?? 'N/A'),
                InfoRow(label: 'Decided By', value: app.decidedBy ?? 'N/A'),
                if (app.decidedAt != null)
                  InfoRow(
                    label: 'Decided At',
                    value: Formatters.dateTime(DateTime.parse(app.decidedAt!)),
                  ),
              ],
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildRiskSection(ApplicationDetailState state) {
    final riskScore = state.application?.riskScore ??
        (state.riskAssessment?['score'] as num?)?.toDouble();
    final riskDecision = state.application?.riskDecision ??
        state.riskAssessment?['decision'] as String?;

    return _SectionCard(
      title: 'Risk Analysis',
      icon: Icons.shield_outlined,
      children: [
        if (riskScore != null) ...[
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: CircularPercentIndicator(
                radius: 60,
                lineWidth: 10,
                percent: (riskScore / 100).clamp(0.0, 1.0),
                center: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${riskScore.toInt()}',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppHelpers.riskColor(riskScore),
                      ),
                    ),
                    Text(
                      Formatters.riskLevel(riskScore),
                      style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
                progressColor: AppHelpers.riskColor(riskScore),
                backgroundColor: AppHelpers.riskColor(riskScore).withValues(alpha: 0.15),
                circularStrokeCap: CircularStrokeCap.round,
              ),
            ),
          ),
        ] else
          const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Risk assessment pending...',
                style: TextStyle(color: AppTheme.textSecondary),
              ),
            ),
          ),
        if (riskDecision != null)
          InfoRow(
            label: 'Decision',
            value: riskDecision.replaceAll('_', ' '),
            valueColor: riskDecision.contains('APPROVE')
                ? AppTheme.successColor
                : riskDecision.contains('REJECT')
                    ? AppTheme.errorColor
                    : AppTheme.warningColor,
          ),
        if (state.riskAssessment?['breakdown'] != null) ...[
          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 4),
          const Text(
            'Score Breakdown',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          ..._buildBreakdown(state.riskAssessment!['breakdown']),
        ],
      ],
    );
  }

  List<Widget> _buildBreakdown(dynamic breakdown) {
    if (breakdown is Map) {
      return breakdown.entries.map<Widget>((entry) {
        final value = entry.value is num ? entry.value.toDouble() : 0.0;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  entry.key.toString().replaceAll('_', ' '),
                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
              ),
              SizedBox(
                width: 100,
                child: LinearProgressIndicator(
                  value: (value / 100).clamp(0.0, 1.0),
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation(AppHelpers.riskColor(value)),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${value.toInt()}',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        );
      }).toList();
    }
    return [];
  }

  Widget _buildFraudSection(ApplicationDetailState state) {
    final fraudFlags = state.application?.fraudFlags ?? [];
    final fraudData = state.fraudChecks;

    return _SectionCard(
      title: 'Fraud Detection',
      icon: Icons.security,
      children: [
        if (fraudFlags.isEmpty && fraudData == null)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, color: AppTheme.successColor, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'No fraud signals detected',
                    style: TextStyle(color: AppTheme.successColor, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          )
        else ...[
          ...fraudFlags.map((flag) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber, size: 18, color: AppTheme.warningColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        flag,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              )),
          if (fraudData is Map) ...[
            if ((fraudData as Map)['checks'] is List)
              ...((fraudData as Map)['checks'] as List).map((check) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Icon(
                          check['passed'] == true ? Icons.check_circle : Icons.warning_amber,
                          size: 18,
                          color: check['passed'] == true
                              ? AppTheme.successColor
                              : AppTheme.warningColor,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                check['name']?.toString() ?? '',
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                              ),
                              if (check['description'] != null)
                                Text(
                                  check['description'].toString(),
                                  style: const TextStyle(
                                      fontSize: 11, color: AppTheme.textSecondary),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )),
          ],
        ],
      ],
    );
  }

  Widget _buildDecisionBar(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _showDecisionDialog(
                  context,
                  ref,
                  AppConstants.decisionReject,
                  'Reject Application',
                  AppTheme.errorColor,
                ),
                icon: const Icon(Icons.cancel_outlined),
                label: const Text('Reject'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.errorColor,
                  side: const BorderSide(color: AppTheme.errorColor),
                  padding: const EdgeInsets.symmetric(vertical: 14),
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
                  'Request Documents',
                  AppTheme.warningColor,
                ),
                icon: const Icon(Icons.description_outlined),
                label: const Text('Docs'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.warningColor,
                  side: const BorderSide(color: AppTheme.warningColor),
                  padding: const EdgeInsets.symmetric(vertical: 14),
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
                  'Approve Application',
                  AppTheme.successColor,
                ),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Approve'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.successColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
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

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: TextStyle(color: color)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              decision == AppConstants.decisionApprove
                  ? 'Are you sure you want to approve this application?'
                  : decision == AppConstants.decisionReject
                      ? 'Please provide a reason for rejection.'
                      : 'Specify which additional documents are required.',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: decision == AppConstants.decisionApprove
                    ? 'Optional: Add approval notes...'
                    : 'Enter reason...',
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
              if (decision != AppConstants.decisionApprove && reason.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please provide a reason')),
                );
                return;
              }
              Navigator.pop(ctx);
              final success = await ref
                  .read(applicationDetailProvider(applicationId).notifier)
                  .makeDecision(
                    applicationId: applicationId,
                    decision: decision,
                    reason: reason.isNotEmpty ? reason : 'Approved by admin',
                  );
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Application ${decision.toLowerCase()}d successfully'),
                    backgroundColor: AppTheme.successColor,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: color),
            child: Text(
              decision == AppConstants.decisionApprove
                  ? 'Approve'
                  : decision == AppConstants.decisionReject
                      ? 'Reject'
                      : 'Request',
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  final String status;

  const _StatusBanner({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = AppHelpers.statusColor(status);
    final icon = AppHelpers.statusIcon(status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Status: ${status.replaceAll('_', ' ')}',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  _statusDescription(status),
                  style: TextStyle(
                    color: color.withValues(alpha: 0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _statusDescription(String status) {
    switch (status) {
      case 'SUBMITTED':
        return 'Application submitted, awaiting processing';
      case 'FRAUD_CHECK':
        return 'Fraud check in progress';
      case 'UNDER_REVIEW':
        return 'Application under manual review';
      case 'PENDING_REVIEW':
        return 'Ready for manual review by staff';
      case 'APPROVED':
        return 'Application approved, pending vehicle assignment';
      case 'REJECTED':
        return 'Application has been rejected';
      case 'ADDITIONAL_DOCS_REQUIRED':
        return 'Additional documents requested from customer';
      default:
        return 'Status unknown';
    }
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;
  final Widget? trailing;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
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
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              if (trailing != null) ...[
                const Spacer(),
                trailing!,
              ],
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

