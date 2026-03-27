import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../loans/data/models/loan_model.dart';
import '../providers/payments_provider.dart';

class PaymentsScreen extends ConsumerStatefulWidget {
  final String loanId;
  final String? customerName;

  const PaymentsScreen({super.key, required this.loanId, this.customerName});

  @override
  ConsumerState<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends ConsumerState<PaymentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _filterMap = const {0: null, 1: 'paid', 2: 'late', 3: 'missed'};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    ref.read(paymentsProvider(widget.loanId).notifier).setFilter(_filterMap[_tabController.index]);
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(paymentsProvider(widget.loanId));

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Payment History', style: TextStyle(fontSize: 18)),
            if (widget.customerName != null)
              Text(
                widget.customerName!,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: Colors.white70),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(paymentsProvider(widget.loanId).notifier).refresh(widget.loanId),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: false,
          indicatorColor: AppTheme.secondaryColor,
          indicatorWeight: 3,
          tabs: [
            Tab(text: 'All (${state.allPayments.length})'),
            Tab(text: 'Paid (${state.paidCount})'),
            Tab(text: 'Late (${state.lateCount})'),
            Tab(text: 'Missed (${state.missedCount})'),
          ],
        ),
      ),
      body: state.isLoading && state.allPayments.isEmpty
          ? const LoadingWidget(message: 'Loading payments...')
          : state.errorMessage != null && state.allPayments.isEmpty
              ? ErrorRetryWidget(
                  message: state.errorMessage!,
                  onRetry: () => ref.read(paymentsProvider(widget.loanId).notifier).refresh(widget.loanId),
                )
              : state.filteredPayments.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.receipt_long_outlined,
                      title: 'No payments found',
                      subtitle: state.filter != null
                          ? 'No ${state.filter} payments'
                          : 'Payment records will appear here',
                    )
                  : RefreshIndicator(
                      onRefresh: () => ref.read(paymentsProvider(widget.loanId).notifier).refresh(widget.loanId),
                      child: Column(
                        children: [
                          // Summary Bar
                          _buildSummaryBar(state),
                          // Payment List
                          Expanded(
                            child: ListView.builder(
                              padding: const EdgeInsets.all(12),
                              itemCount: state.filteredPayments.length,
                              itemBuilder: (context, index) {
                                return _PaymentCard(payment: state.filteredPayments[index]);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
    );
  }

  Widget _buildSummaryBar(PaymentsState state) {
    final totalPaid = state.allPayments
        .where((p) => p.amountPaid != null)
        .fold<double>(0, (sum, p) => sum + p.amountPaid!);
    final totalDue = state.allPayments
        .where((p) => p.amountDue != null)
        .fold<double>(0, (sum, p) => sum + p.amountDue!);

    return Container(
      margin: const EdgeInsets.all(12),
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
      child: Row(
        children: [
          Expanded(
            child: _SummaryItem(
              label: 'Total Paid',
              value: Formatters.compactCurrency(totalPaid),
              color: AppTheme.successColor,
              icon: Icons.check_circle,
            ),
          ),
          Container(width: 1, height: 40, color: AppTheme.dividerColor),
          Expanded(
            child: _SummaryItem(
              label: 'Total Due',
              value: Formatters.compactCurrency(totalDue),
              color: AppTheme.infoColor,
              icon: Icons.account_balance_wallet,
            ),
          ),
          Container(width: 1, height: 40, color: AppTheme.dividerColor),
          Expanded(
            child: _SummaryItem(
              label: 'Overdue',
              value: Formatters.compactCurrency((totalDue - totalPaid).clamp(0, double.infinity)),
              color: state.missedCount > 0 ? AppTheme.errorColor : AppTheme.textSecondary,
              icon: Icons.warning_amber,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _SummaryItem({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
      ],
    );
  }
}

class _PaymentCard extends StatelessWidget {
  final PaymentModel payment;

  const _PaymentCard({required this.payment});

  @override
  Widget build(BuildContext context) {
    final isLate = payment.isLate ?? false;
    final isPaid = payment.status?.toUpperCase() == 'PAID';
    final isMissed = payment.status?.toUpperCase() == 'MISSED' || payment.status?.toUpperCase() == 'OVERDUE';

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

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: isMissed
            ? Border.all(color: AppTheme.errorColor.withValues(alpha: 0.3))
            : isLate
                ? Border.all(color: AppTheme.warningColor.withValues(alpha: 0.3))
                : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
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
              child: Icon(statusIcon, color: statusColor, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Due: ${payment.dueDateTime != null ? Formatters.date(payment.dueDateTime!) : "N/A"}',
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                      if (isLate) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.warningColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'LATE${payment.daysOverdue != null ? " ${payment.daysOverdue}d" : ""}',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.warningColor,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (payment.paymentDateTime != null)
                    Text(
                      'Paid: ${Formatters.date(payment.paymentDateTime!)}',
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                  if (payment.paymentMethod != null)
                    Text(
                      payment.paymentMethod!,
                      style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                    ),
                  if (payment.transactionRef != null)
                    Text(
                      'Ref: ${payment.transactionRef}',
                      style: const TextStyle(fontSize: 11, color: AppTheme.textHint),
                    ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (payment.amountDue != null)
                  Text(
                    Formatters.currency(payment.amountDue!),
                    style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                  ),
                Text(
                  payment.amountPaid != null
                      ? Formatters.currency(payment.amountPaid!)
                      : 'Unpaid',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: isPaid ? AppTheme.successColor : statusColor,
                  ),
                ),
                const SizedBox(height: 4),
                StatusBadge(
                  status: payment.status ?? 'PENDING',
                  fontSize: 10,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

