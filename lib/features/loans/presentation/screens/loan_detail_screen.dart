import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../data/models/loan_model.dart';
import '../providers/loans_provider.dart';
import '../../../call_logs/presentation/widgets/call_customer_widget.dart';

class LoanDetailScreen extends ConsumerWidget {
  final String loanId;

  const LoanDetailScreen({super.key, required this.loanId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(loanDetailProvider(loanId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Loan Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref
                .read(loanDetailProvider(loanId).notifier)
                .loadLoanDetail(loanId),
          ),
          if (state.loan != null)
            PopupMenuButton<String>(
              onSelected: (action) => _handleAction(context, ref, action, state.loan!),
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'payments',
                  child: ListTile(
                    leading: Icon(Icons.receipt_long),
                    title: Text('Payment History'),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const PopupMenuItem(
                  value: 'notify',
                  child: ListTile(
                    leading: Icon(Icons.notifications_active),
                    title: Text('Send Alert'),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
        ],
      ),
      body: state.isLoading
          ? const LoadingWidget(message: 'Loading loan details...')
          : state.errorMessage != null
              ? ErrorRetryWidget(
                  message: state.errorMessage!,
                  onRetry: () => ref
                      .read(loanDetailProvider(loanId).notifier)
                      .loadLoanDetail(loanId),
                )
              : state.loan == null
                  ? const EmptyStateWidget(
                      icon: Icons.error_outline,
                      title: 'Loan not found',
                    )
                  : _buildContent(context, ref, state),
      bottomNavigationBar: state.loan != null
          ? _buildBottomBar(context, state.loan!)
          : null,
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, LoanDetailState state) {
    final loan = state.loan!;
    final isDefault = loan.isInDefault;
    final hasWarning = loan.hasLatePayments;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status Banner
          _buildStatusBanner(loan, isDefault, hasWarning),
          const SizedBox(height: 16),

          // Repayment Progress
          _buildRepaymentProgress(loan, isDefault, hasWarning),
          const SizedBox(height: 16),

          // Customer Information
          _buildSection(
            'Customer Information',
            Icons.person_outline,
            [
              _InfoRow(
                label: 'Full Name',
                value: loan.effectiveCustomerName.isNotEmpty
                    ? loan.effectiveCustomerName
                    : 'N/A',
              ),
              _InfoRow(
                label: 'Phone',
                value: loan.effectiveCustomerPhone != null
                    ? Formatters.phoneNumber(loan.effectiveCustomerPhone!)
                    : 'N/A',
              ),
              _InfoRow(
                label: 'Email',
                value: loan.effectiveCustomerEmail ?? 'N/A',
              ),
              if (loan.effectiveEmployer != null)
                _InfoRow(
                  label: 'Employer',
                  value: loan.effectiveEmployer!,
                ),
              if (loan.effectiveEmploymentType != null)
                _InfoRow(
                  label: 'Employment',
                  value: loan.effectiveEmploymentType!.replaceAll('_', ' '),
                ),
              if (loan.effectiveMonthlyIncome != null)
                _InfoRow(
                  label: 'Monthly Income',
                  value: Formatters.currency(loan.effectiveMonthlyIncome!),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Application Details
          _buildSection(
            'Application Details',
            Icons.description_outlined,
            [
              if (loan.effectiveApplicationNumber != null)
                _InfoRow(
                  label: 'Application No.',
                  value: loan.effectiveApplicationNumber!,
                  valueColor: AppTheme.primaryColor,
                ),
              _InfoRow(
                label: 'Loan Number',
                value: loan.loanNumber ?? 'N/A',
                valueColor: AppTheme.primaryColor,
              ),
              if (loan.application?.status != null)
                _InfoRow(
                  label: 'Application Status',
                  value: loan.application!.status!.replaceAll('_', ' '),
                  valueColor: loan.application!.status == 'APPROVED'
                      ? AppTheme.successColor
                      : loan.application!.status == 'REJECTED'
                          ? AppTheme.errorColor
                          : null,
                ),
              _InfoRow(
                label: 'Loan Status',
                value: (loan.status ?? 'N/A').replaceAll('_', ' '),
                valueColor: loan.status == 'ACTIVE'
                    ? AppTheme.successColor
                    : loan.status == 'DEFAULTED'
                        ? AppTheme.errorColor
                        : null,
              ),
              _InfoRow(
                label: 'Interest Method',
                value: (loan.interestCalculationMethod ?? 'N/A')
                    .replaceAll('_', ' '),
              ),
              if (loan.effectiveVehiclePrice != null)
                _InfoRow(
                  label: 'Vehicle Price',
                  value: Formatters.currency(loan.effectiveVehiclePrice!),
                ),
              if (loan.effectiveDepositAmount != null)
                _InfoRow(
                  label: 'Deposit Paid',
                  value: Formatters.currency(loan.effectiveDepositAmount!),
                  valueColor: AppTheme.successColor,
                ),
              if (loan.application?.decisionReason != null)
                _InfoRow(
                  label: 'Decision',
                  value: loan.application!.decisionReason!,
                ),
              if (loan.createdAt != null)
                _InfoRow(
                  label: 'Created',
                  value: Formatters.dateTime(DateTime.parse(loan.createdAt!)),
                ),
              if (loan.updatedAt != null)
                _InfoRow(
                  label: 'Last Updated',
                  value: Formatters.dateTime(DateTime.parse(loan.updatedAt!)),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Risk Assessment (from application)
          if (loan.effectiveRiskScore != null || loan.effectiveFraudScore != null)
            ...[
              _buildSection(
                'Risk Assessment',
                Icons.security_outlined,
                [
                  if (loan.effectiveRiskScore != null)
                    _InfoRow(
                      label: 'Risk Score',
                      value: loan.effectiveRiskScore!.toStringAsFixed(1),
                      valueColor: loan.effectiveRiskScore! >= 80
                          ? AppTheme.successColor
                          : loan.effectiveRiskScore! >= 60
                              ? AppTheme.warningColor
                              : AppTheme.errorColor,
                    ),
                  if (loan.effectiveRiskLevel != null)
                    _InfoRow(
                      label: 'Risk Level',
                      value: loan.effectiveRiskLevel!,
                      valueColor: loan.effectiveRiskLevel == 'LOW'
                          ? AppTheme.successColor
                          : loan.effectiveRiskLevel == 'MEDIUM'
                              ? AppTheme.warningColor
                              : AppTheme.errorColor,
                    ),
                  if (loan.effectiveFraudScore != null)
                    _InfoRow(
                      label: 'Fraud Score',
                      value: loan.effectiveFraudScore!.toStringAsFixed(2),
                      valueColor: loan.effectiveFraudScore! <= 0.3
                          ? AppTheme.successColor
                          : loan.effectiveFraudScore! <= 0.6
                              ? AppTheme.warningColor
                              : AppTheme.errorColor,
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],

          // Loan Financial Details
          _buildSection(
            'Loan Details',
            Icons.account_balance_outlined,
            [
              _InfoRow(
                label: 'Principal Amount',
                value: loan.effectiveLoanAmount != null
                    ? Formatters.currency(loan.effectiveLoanAmount!)
                    : 'N/A',
                valueColor: AppTheme.primaryColor,
              ),
              _InfoRow(
                label: 'Interest Rate',
                value: loan.interestRate != null
                    ? '${loan.interestRate!.toStringAsFixed(1)}%'
                    : 'N/A',
              ),
              _InfoRow(
                label: 'Monthly Installment',
                value: loan.monthlyInstallment != null
                    ? Formatters.currency(loan.monthlyInstallment!)
                    : 'N/A',
                valueColor: AppTheme.primaryColor,
              ),
              _InfoRow(
                label: 'Total Payable',
                value: loan.totalPayable != null
                    ? Formatters.currency(loan.totalPayable!)
                    : 'N/A',
              ),
              _InfoRow(
                label: 'Total Paid',
                value: loan.totalPaid != null
                    ? Formatters.currency(loan.totalPaid!)
                    : 'N/A',
                valueColor: AppTheme.successColor,
              ),
              _InfoRow(
                label: 'Outstanding Balance',
                value: loan.effectiveBalance != null
                    ? Formatters.currency(loan.effectiveBalance!)
                    : 'N/A',
                valueColor: AppTheme.errorColor,
              ),
              _InfoRow(
                label: 'Repayment Period',
                value: '${loan.repaymentPeriodMonths ?? 0} months',
              ),
              _InfoRow(
                label: 'Months Paid',
                value: '${loan.effectiveMonthsPaid} of ${loan.repaymentPeriodMonths ?? 0}',
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Schedule Information
          _buildSection(
            'Schedule',
            Icons.calendar_today_outlined,
            [
              _InfoRow(
                label: 'Disbursement Date',
                value: loan.effectiveStartDate != null
                    ? Formatters.date(DateTime.parse(loan.effectiveStartDate!))
                    : 'N/A',
              ),
              _InfoRow(
                label: 'Maturity Date',
                value: loan.effectiveEndDate != null
                    ? Formatters.date(DateTime.parse(loan.effectiveEndDate!))
                    : 'N/A',
              ),
              _InfoRow(
                label: 'Next Payment',
                value: loan.nextPaymentDateTime != null
                    ? Formatters.date(loan.nextPaymentDateTime!)
                    : 'N/A',
                valueColor: loan.nextPaymentDateTime != null &&
                        loan.nextPaymentDateTime!.isBefore(DateTime.now())
                    ? AppTheme.errorColor
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Risk Indicators
          _buildRiskIndicators(loan),
          const SizedBox(height: 16),

          // Recent Payments Section
          _buildRecentPayments(state.payments),
          const SizedBox(height: 16),

          // Call Customer Action
          if (loan.effectiveCustomerPhone != null &&
              loan.effectiveCustomerPhone!.isNotEmpty) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => initiateCustomerCall(
                  context: context,
                  ref: ref,
                  loanId: loan.id ?? '',
                  customerId: loan.customerId ?? '',
                  customerName: loan.effectiveCustomerName.isNotEmpty
                      ? loan.effectiveCustomerName
                      : 'Customer',
                  phoneNumber: loan.effectiveCustomerPhone!,
                ),
                icon: const Icon(Icons.call, size: 20),
                label: Text(
                  'Call ${loan.effectiveCustomerName.isNotEmpty ? loan.effectiveCustomerName.split(' ').first : "Customer"}',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.successColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () => context.push(
                  '/call-logs?loanId=${loan.id ?? ''}&customerId=${loan.customerId ?? ''}&customerName=${Uri.encodeComponent(loan.effectiveCustomerName)}',
                ),
                icon: const Icon(Icons.history, size: 18),
                label: const Text('View Call History'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],

        ],
      ),
    );
  }

  Widget _buildStatusBanner(LoanModel loan, bool isDefault, bool hasWarning) {
    Color color;
    IconData icon;
    String statusText;
    String description;

    if (isDefault) {
      color = AppTheme.errorColor;
      icon = Icons.dangerous;
      statusText = 'DEFAULTED';
      description = 'This loan has ${loan.missedPayments ?? 0} missed payments and is in default status.';
    } else if (hasWarning) {
      color = AppTheme.warningColor;
      icon = Icons.warning_amber;
      statusText = 'AT RISK';
      description = 'This loan has ${loan.latePayments ?? 0} late and ${loan.missedPayments ?? 0} missed payments.';
    } else {
      color = AppTheme.successColor;
      icon = Icons.check_circle;
      statusText = loan.status ?? 'ACTIVE';
      description = 'Loan is in good standing with regular payments.';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusText.replaceAll('_', ' '),
                  style: TextStyle(
                    color: color,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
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

  Widget _buildRepaymentProgress(LoanModel loan, bool isDefault, bool hasWarning) {
    final progress = loan.progressPercent;
    final progressColor = isDefault
        ? AppTheme.errorColor
        : hasWarning
            ? AppTheme.warningColor
            : AppTheme.successColor;

    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Column(
        children: [
          Row(
            children: [
              CircularPercentIndicator(
                radius: 50,
                lineWidth: 10,
                percent: progress,
                center: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${(progress * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: progressColor,
                      ),
                    ),
                    const Text(
                      'Paid',
                      style: TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
                progressColor: progressColor,
                backgroundColor: progressColor.withValues(alpha: 0.15),
                circularStrokeCap: CircularStrokeCap.round,
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Paid',
                            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                        Text(
                          loan.totalPaid != null
                              ? Formatters.compactCurrency(loan.totalPaid!)
                              : 'N/A',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.successColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Balance',
                            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                        Text(
                          loan.effectiveBalance != null
                              ? Formatters.compactCurrency(loan.effectiveBalance!)
                              : 'N/A',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.errorColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Months',
                            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                        Text(
                          '${loan.effectiveMonthsPaid}/${loan.repaymentPeriodMonths ?? 0}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearPercentIndicator(
            lineHeight: 8,
            percent: progress,
            backgroundColor: Colors.grey.shade200,
            progressColor: progressColor,
            barRadius: const Radius.circular(10),
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                loan.effectiveStartDate != null
                    ? Formatters.shortDate(DateTime.parse(loan.effectiveStartDate!))
                    : 'Start',
                style: const TextStyle(fontSize: 10, color: AppTheme.textHint),
              ),
              Text(
                loan.effectiveEndDate != null
                    ? Formatters.shortDate(DateTime.parse(loan.effectiveEndDate!))
                    : 'End',
                style: const TextStyle(fontSize: 10, color: AppTheme.textHint),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRiskIndicators(LoanModel loan) {
    return Container(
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
              const Icon(Icons.shield_outlined, size: 20, color: AppTheme.primaryColor),
              const SizedBox(width: 8),
              const Text(
                'Risk Indicators',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _RiskIndicatorRow(
            icon: Icons.payment,
            label: 'Late Payments',
            value: '${loan.latePayments ?? 0}',
            color: (loan.latePayments ?? 0) > 0 ? AppTheme.warningColor : AppTheme.successColor,
            severity: (loan.latePayments ?? 0) > 2 ? 'HIGH' : (loan.latePayments ?? 0) > 0 ? 'MEDIUM' : 'LOW',
          ),
          const SizedBox(height: 10),
          _RiskIndicatorRow(
            icon: Icons.cancel_outlined,
            label: 'Missed Payments',
            value: '${loan.missedPayments ?? 0}',
            color: (loan.missedPayments ?? 0) > 0 ? AppTheme.errorColor : AppTheme.successColor,
            severity: (loan.missedPayments ?? 0) >= 3 ? 'CRITICAL' : (loan.missedPayments ?? 0) > 0 ? 'HIGH' : 'LOW',
          ),
          const SizedBox(height: 10),
          _RiskIndicatorRow(
            icon: Icons.timelapse,
            label: 'Next Payment Due',
            value: loan.nextPaymentDateTime != null
                ? Formatters.date(loan.nextPaymentDateTime!)
                : 'N/A',
            color: loan.nextPaymentDateTime != null &&
                    loan.nextPaymentDateTime!.isBefore(DateTime.now())
                ? AppTheme.errorColor
                : AppTheme.infoColor,
            severity: loan.nextPaymentDateTime != null &&
                    loan.nextPaymentDateTime!.isBefore(DateTime.now())
                ? 'OVERDUE'
                : 'OK',
          ),
          const SizedBox(height: 10),
          _RiskIndicatorRow(
            icon: Icons.gavel,
            label: 'Default Status',
            value: loan.isInDefault ? 'Yes' : 'No',
            color: loan.isInDefault ? AppTheme.errorColor : AppTheme.successColor,
            severity: loan.isInDefault ? 'CRITICAL' : 'LOW',
          ),
        ],
      ),
    );
  }

  Widget _buildRecentPayments(List<PaymentModel> payments) {
    return Container(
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
              const Icon(Icons.receipt_long, size: 20, color: AppTheme.primaryColor),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Recent Payments',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                onPressed: null, // Navigation handled by bottom bar
                child: const Text('View All'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (payments.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: Text(
                  'No payment records yet',
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
              ),
            )
          else
            ...payments.take(5).map((payment) => _RecentPaymentTile(payment: payment)),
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

  Widget _buildBottomBar(BuildContext context, LoanModel loan) {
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
                onPressed: () {
                  context.push('/notifications');
                },
                icon: const Icon(Icons.notifications_active, size: 18),
                label: const Text('Send Alert'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.warningColor,
                  side: const BorderSide(color: AppTheme.warningColor),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: () {
                  context.push(
                    '/loans/$loanId/payments',
                    extra: {'customer': loan.effectiveCustomerName},
                  );
                },
                icon: const Icon(Icons.receipt_long, size: 18),
                label: const Text('Payment History'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleAction(BuildContext context, WidgetRef ref, String action, LoanModel loan) {
    switch (action) {
      case 'payments':
        context.push(
          '/loans/$loanId/payments',
          extra: {'customer': loan.effectiveCustomerName},
        );
        break;
      case 'notify':
        context.push('/notifications');
        break;
    }
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: valueColor ?? AppTheme.textPrimary,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

class _RiskIndicatorRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final String severity;

  const _RiskIndicatorRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.severity,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              severity,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentPaymentTile extends StatelessWidget {
  final PaymentModel payment;

  const _RecentPaymentTile({required this.payment});

  @override
  Widget build(BuildContext context) {
    final isPaid = payment.status?.toUpperCase() == 'PAID';
    final isLate = payment.isLate ?? false;
    final isMissed = payment.status?.toUpperCase() == 'MISSED' ||
        payment.status?.toUpperCase() == 'OVERDUE';

    Color statusColor;
    IconData statusIcon;
    if (isPaid && !isLate) {
      statusColor = AppTheme.successColor;
      statusIcon = Icons.check_circle;
    } else if (isPaid && isLate) {
      statusColor = AppTheme.warningColor;
      statusIcon = Icons.check_circle_outline;
    } else if (isMissed) {
      statusColor = AppTheme.errorColor;
      statusIcon = Icons.cancel;
    } else {
      statusColor = AppTheme.textSecondary;
      statusIcon = Icons.schedule;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(statusIcon, color: statusColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  payment.dueDateTime != null
                      ? Formatters.date(payment.dueDateTime!)
                      : 'N/A',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
                if (isLate)
                  Text(
                    'Late${payment.daysOverdue != null ? " by ${payment.daysOverdue} days" : ""}',
                    style: const TextStyle(fontSize: 11, color: AppTheme.warningColor),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                payment.amountPaid != null
                    ? Formatters.compactCurrency(payment.amountPaid!)
                    : payment.amountDue != null
                        ? Formatters.compactCurrency(payment.amountDue!)
                        : 'N/A',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
              Text(
                payment.status?.toUpperCase() ?? 'PENDING',
                style: TextStyle(fontSize: 10, color: statusColor),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
