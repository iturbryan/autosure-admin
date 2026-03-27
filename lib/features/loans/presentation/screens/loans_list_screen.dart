import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../data/models/loan_model.dart';
import '../providers/loans_provider.dart';

class LoansListScreen extends ConsumerStatefulWidget {
  final String? initialFilter;
  const LoansListScreen({super.key, this.initialFilter});

  @override
  ConsumerState<LoansListScreen> createState() => _LoansListScreenState();
}

class _LoansListScreenState extends ConsumerState<LoansListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _filterMap = const {0: null, 1: 'active', 2: 'default'};

  @override
  void initState() {
    super.initState();
    int initialIndex = 0;
    if (widget.initialFilter == 'default') initialIndex = 2;
    if (widget.initialFilter == 'active') initialIndex = 1;

    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: initialIndex,
    );
    _tabController.addListener(_onTabChanged);
    Future.microtask(() {
      ref.read(loansProvider.notifier).loadLoans(filter: _filterMap[initialIndex]);
    });
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    ref.read(loansProvider.notifier).setFilter(_filterMap[_tabController.index]);
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loansProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Loan Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearchDialog(),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(loansProvider.notifier).refresh(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: false,
          indicatorColor: AppTheme.secondaryColor,
          indicatorWeight: 3,
          tabs: [
            Tab(text: 'All (${state.loans.length})'),
            Tab(text: 'Active (${state.activeCount})'),
            Tab(text: 'Default (${state.defaultCount})'),
          ],
        ),
      ),
      body: state.isLoading && state.loans.isEmpty
          ? const LoadingWidget(message: 'Loading loans...')
          : state.errorMessage != null && state.loans.isEmpty
              ? ErrorRetryWidget(
                  message: state.errorMessage!,
                  onRetry: () => ref.read(loansProvider.notifier).refresh(),
                )
              : state.filteredLoans.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.account_balance_outlined,
                      title: 'No loans found',
                      subtitle: state.filter == 'default'
                          ? 'No defaulted loans — great news!'
                          : 'Loans will appear here once applications are approved',
                    )
                  : RefreshIndicator(
                      onRefresh: () => ref.read(loansProvider.notifier).refresh(),
                      child: ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: state.filteredLoans.length,
                        itemBuilder: (context, index) {
                          return _LoanCard(loan: state.filteredLoans[index]);
                        },
                      ),
                    ),
    );
  }

  void _showSearchDialog() {
    showSearch(context: context, delegate: _LoanSearchDelegate(ref));
  }
}

class _LoanCard extends StatelessWidget {
  final LoanModel loan;

  const _LoanCard({required this.loan});

  @override
  Widget build(BuildContext context) {
    final isDefault = loan.isInDefault;
    final hasWarning = loan.hasLatePayments;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: isDefault
            ? Border.all(color: AppTheme.errorColor.withValues(alpha: 0.3), width: 1.5)
            : null,
        boxShadow: [
          BoxShadow(
            color: (isDefault ? AppTheme.errorColor : Colors.black).withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          if (loan.id != null) {
            context.push('/loans/${loan.id}');
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row - Customer Info
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: (isDefault
                            ? AppTheme.errorColor
                            : AppTheme.primaryColor)
                        .withValues(alpha: 0.1),
                    child: Text(
                      loan.effectiveCustomerName.isNotEmpty
                          ? Formatters.initials(loan.effectiveCustomerName)
                          : '?',
                      style: TextStyle(
                        color: isDefault ? AppTheme.errorColor : AppTheme.primaryColor,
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
                          loan.effectiveCustomerName.isNotEmpty
                              ? loan.effectiveCustomerName
                              : 'Unknown Customer',
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            if (loan.effectiveCustomerPhone != null) ...[
                              Icon(Icons.phone, size: 11, color: AppTheme.textSecondary),
                              const SizedBox(width: 3),
                              Text(
                                loan.effectiveCustomerPhone!,
                                style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                              ),
                              const SizedBox(width: 8),
                            ],
                            if (loan.effectiveCustomerEmail != null) ...[
                              Icon(Icons.email_outlined, size: 11, color: AppTheme.textSecondary),
                              const SizedBox(width: 3),
                              Flexible(
                                child: Text(
                                  loan.effectiveCustomerEmail!,
                                  style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      StatusBadge(
                        status: isDefault
                            ? 'DEFAULTED'
                            : hasWarning
                                ? 'OVERDUE'
                                : loan.status ?? 'ACTIVE',
                      ),
                      if (loan.missedPayments != null && loan.missedPayments! > 0) ...[
                        const SizedBox(height: 4),
                        Text(
                          '${loan.missedPayments} missed',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppTheme.errorColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Loan Number + Application ID row
              if (loan.loanNumber != null || loan.applicationId != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      if (loan.loanNumber != null) ...[
                        Icon(Icons.tag, size: 12, color: AppTheme.primaryColor),
                        const SizedBox(width: 4),
                        Text(
                          loan.loanNumber!,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ],
                      if (loan.loanNumber != null && loan.interestCalculationMethod != null)
                        const Spacer(),
                      if (loan.interestCalculationMethod != null) ...[
                        Icon(Icons.calculate_outlined, size: 12, color: AppTheme.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          loan.interestCalculationMethod!.replaceAll('_', ' '),
                          style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                        ),
                      ],
                    ],
                  ),
                ),
              if (loan.loanNumber != null || loan.applicationId != null)
                const SizedBox(height: 10),

              // Vehicle info (if available)
              if (loan.vehicleDescription != null || loan.vehicleRegistration != null) ...[
                Row(
                  children: [
                    Icon(Icons.directions_car_outlined, size: 13, color: AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        loan.vehicleDescription ?? loan.vehicleRegistration ?? '',
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
              ],

              const Divider(height: 1),
              const SizedBox(height: 14),

              // Financial Info - use effective getters
              Row(
                children: [
                  Expanded(
                    child: _LoanInfoItem(
                      label: 'Principal',
                      value: loan.effectiveLoanAmount != null
                          ? Formatters.compactCurrency(loan.effectiveLoanAmount!)
                          : 'N/A',
                    ),
                  ),
                  Expanded(
                    child: _LoanInfoItem(
                      label: 'Monthly',
                      value: loan.monthlyInstallment != null
                          ? Formatters.compactCurrency(loan.monthlyInstallment!)
                          : 'N/A',
                    ),
                  ),
                  Expanded(
                    child: _LoanInfoItem(
                      label: 'Balance',
                      value: loan.effectiveBalance != null
                          ? Formatters.compactCurrency(loan.effectiveBalance!)
                          : 'N/A',
                      valueColor: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Progress Bar
              LinearPercentIndicator(
                lineHeight: 8,
                percent: loan.progressPercent,
                backgroundColor: Colors.grey.shade200,
                progressColor: isDefault
                    ? AppTheme.errorColor
                    : hasWarning
                        ? AppTheme.warningColor
                        : AppTheme.successColor,
                barRadius: const Radius.circular(10),
                padding: EdgeInsets.zero,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${(loan.progressPercent * 100).toStringAsFixed(0)}% paid • ${loan.effectiveMonthsPaid}/${loan.repaymentPeriodMonths ?? 0} months',
                    style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                  ),
                  if (loan.nextPaymentDateTime != null)
                    Text(
                      'Next: ${Formatters.shortDate(loan.nextPaymentDateTime!)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: loan.nextPaymentDateTime!.isBefore(DateTime.now())
                            ? AppTheme.errorColor
                            : AppTheme.textSecondary,
                        fontWeight: loan.nextPaymentDateTime!.isBefore(DateTime.now())
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoanInfoItem extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _LoanInfoItem({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: valueColor ?? AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _LoanSearchDelegate extends SearchDelegate<String> {
  final WidgetRef ref;

  _LoanSearchDelegate(this.ref);

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [IconButton(icon: const Icon(Icons.clear), onPressed: () => query = '')];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => close(context, ''));
  }

  @override
  Widget buildResults(BuildContext context) => _buildSearchResults();

  @override
  Widget buildSuggestions(BuildContext context) => _buildSearchResults();

  Widget _buildSearchResults() {
    final state = ref.watch(loansProvider);
    final filtered = state.loans.where((loan) {
      final q = query.toLowerCase();
      return (loan.effectiveCustomerName.toLowerCase().contains(q)) ||
          (loan.effectiveCustomerPhone?.contains(q) ?? false) ||
          (loan.effectiveCustomerEmail?.toLowerCase().contains(q) ?? false) ||
          (loan.loanNumber?.toLowerCase().contains(q) ?? false) ||
          (loan.vehicleRegistration?.toLowerCase().contains(q) ?? false) ||
          (loan.vehicleDescription?.toLowerCase().contains(q) ?? false);
    }).toList();

    if (query.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.search,
        title: 'Search Loans',
        subtitle: 'Search by customer name, phone, email, loan number, or vehicle',
      );
    }

    if (filtered.isEmpty) {
      return const EmptyStateWidget(icon: Icons.search_off, title: 'No results found');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: filtered.length,
      itemBuilder: (context, index) => _LoanCard(loan: filtered[index]),
    );
  }
}
