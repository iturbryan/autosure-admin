import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/stat_card.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';

class ReportsAnalyticsScreen extends ConsumerStatefulWidget {
  const ReportsAnalyticsScreen({super.key});

  @override
  ConsumerState<ReportsAnalyticsScreen> createState() => _ReportsAnalyticsScreenState();
}

class _ReportsAnalyticsScreenState extends ConsumerState<ReportsAnalyticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    Future.microtask(() => ref.read(dashboardProvider.notifier).loadDashboard());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dashboardProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(dashboardProvider.notifier).loadDashboard(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppTheme.secondaryColor,
          indicatorWeight: 3,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Applications'),
            Tab(text: 'Loans'),
            Tab(text: 'Collections'),
          ],
        ),
      ),
      body: state.isLoading
          ? const LoadingWidget(message: 'Loading reports...')
          : TabBarView(
              controller: _tabController,
              children: [
                _OverviewTab(state: state),
                _ApplicationsTab(state: state),
                _LoansTab(state: state),
                _CollectionsTab(state: state),
              ],
            ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  final DashboardState state;

  const _OverviewTab({required this.state});

  @override
  Widget build(BuildContext context) {
    final stats = state.stats;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Platform Overview',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 4),
          const Text(
            'Key performance indicators at a glance',
            style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 20),

          // KPI Cards
          GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              StatCard(
                title: 'Total Applications',
                value: '${stats.totalApplicationsToday}',
                icon: Icons.description,
                color: AppTheme.infoColor,
              ),
              StatCard(
                title: 'Approval Rate',
                value: stats.approvalRate != null
                    ? '${stats.approvalRate!.toStringAsFixed(1)}%'
                    : 'N/A',
                icon: Icons.trending_up,
                color: AppTheme.successColor,
              ),
              StatCard(
                title: 'Active Loans',
                value: '${stats.activeLoans}',
                icon: Icons.account_balance,
                color: AppTheme.primaryColor,
              ),
              StatCard(
                title: 'Default Rate',
                value: stats.defaultRate != null
                    ? '${stats.defaultRate!.toStringAsFixed(1)}%'
                    : 'N/A',
                icon: Icons.warning_amber,
                color: stats.loansInDefault > 0 ? AppTheme.errorColor : AppTheme.textSecondary,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Summary Metrics
          _MetricCard(
            title: 'Financial Summary',
            icon: Icons.monetization_on,
            metrics: [
              _Metric(
                label: 'Total Disbursed',
                value: stats.totalDisbursed != null
                    ? Formatters.currency(stats.totalDisbursed!)
                    : 'N/A',
                color: AppTheme.primaryColor,
              ),
              _Metric(
                label: 'Total Collected',
                value: stats.totalCollected != null
                    ? Formatters.currency(stats.totalCollected!)
                    : 'N/A',
                color: AppTheme.successColor,
              ),
              _Metric(
                label: 'Repayment Rate',
                value: stats.repaymentRate != null
                    ? '${stats.repaymentRate!.toStringAsFixed(1)}%'
                    : 'N/A',
                color: AppTheme.infoColor,
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _ApplicationsTab extends StatelessWidget {
  final DashboardState state;

  const _ApplicationsTab({required this.state});

  @override
  Widget build(BuildContext context) {
    final stats = state.stats;
    final pending = stats.pendingApplications;
    final approved = stats.approvedApplications;
    final rejected = stats.rejectedApplications;
    final total = pending + approved + rejected;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Application Analytics',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 20),

          // Distribution Chart
          _ChartCard(
            title: 'Application Distribution',
            child: SizedBox(
              height: 220,
              child: total == 0
                  ? const Center(child: Text('No data available', style: TextStyle(color: AppTheme.textSecondary)))
                  : Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: PieChart(
                            PieChartData(
                              sectionsSpace: 3,
                              centerSpaceRadius: 40,
                              sections: [
                                PieChartSectionData(
                                  value: pending.toDouble().clamp(0.1, double.infinity),
                                  color: AppTheme.warningColor,
                                  title: '$pending',
                                  titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                                  radius: 55,
                                ),
                                PieChartSectionData(
                                  value: approved.toDouble().clamp(0.1, double.infinity),
                                  color: AppTheme.successColor,
                                  title: '$approved',
                                  titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                                  radius: 55,
                                ),
                                PieChartSectionData(
                                  value: rejected.toDouble().clamp(0.1, double.infinity),
                                  color: AppTheme.errorColor,
                                  title: '$rejected',
                                  titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                                  radius: 55,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          flex: 2,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _LegendItem(color: AppTheme.warningColor, label: 'Pending', value: '$pending'),
                              const SizedBox(height: 14),
                              _LegendItem(color: AppTheme.successColor, label: 'Approved', value: '$approved'),
                              const SizedBox(height: 14),
                              _LegendItem(color: AppTheme.errorColor, label: 'Rejected', value: '$rejected'),
                              const SizedBox(height: 14),
                              const Divider(),
                              _LegendItem(color: AppTheme.textPrimary, label: 'Total', value: '$total'),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 20),

          // Approval Rate Bar
          _ChartCard(
            title: 'Approval Rate',
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _RateBar(
                        label: 'Approval',
                        percent: total > 0 ? approved / total : 0,
                        color: AppTheme.successColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _RateBar(
                        label: 'Rejection',
                        percent: total > 0 ? rejected / total : 0,
                        color: AppTheme.errorColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _RateBar(
                        label: 'Pending',
                        percent: total > 0 ? pending / total : 0,
                        color: AppTheme.warningColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Applications Per Day Chart
          if (stats.applicationsPerDay != null && stats.applicationsPerDay!.isNotEmpty)
            _ChartCard(
              title: 'Applications Per Day',
              child: SizedBox(
                height: 200,
                child: BarChart(
                  BarChartData(
                    barGroups: stats.applicationsPerDay!
                        .asMap()
                        .entries
                        .map((e) => BarChartGroupData(
                              x: e.key,
                              barRods: [
                                BarChartRodData(
                                  toY: e.value.value,
                                  color: AppTheme.primaryColor,
                                  width: 16,
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                                ),
                              ],
                            ))
                        .toList(),
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final idx = value.toInt();
                            if (idx >= 0 && idx < stats.applicationsPerDay!.length) {
                              return Text(
                                stats.applicationsPerDay![idx].label,
                                style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                              );
                            }
                            return const Text('');
                          },
                        ),
                      ),
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    borderData: FlBorderData(show: false),
                    gridData: const FlGridData(show: false),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _LoansTab extends StatelessWidget {
  final DashboardState state;

  const _LoansTab({required this.state});

  @override
  Widget build(BuildContext context) {
    final stats = state.stats;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Loan Analytics',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 20),

          // Loan Overview
          Row(
            children: [
              Expanded(
                child: _KpiTile(
                  label: 'Active Loans',
                  value: '${stats.activeLoans}',
                  icon: Icons.account_balance,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KpiTile(
                  label: 'In Default',
                  value: '${stats.loansInDefault}',
                  icon: Icons.warning_amber,
                  color: stats.loansInDefault > 0 ? AppTheme.errorColor : AppTheme.successColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Default Rate
          _ChartCard(
            title: 'Loan Health',
            child: Column(
              children: [
                _RateBar(
                  label: 'Default Rate',
                  percent: stats.defaultRate != null ? stats.defaultRate! / 100 : 0,
                  color: AppTheme.errorColor,
                ),
                const SizedBox(height: 16),
                _RateBar(
                  label: 'Repayment Rate',
                  percent: stats.repaymentRate != null ? stats.repaymentRate! / 100 : 0,
                  color: AppTheme.successColor,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Loan Status Distribution
          _ChartCard(
            title: 'Loan Status Distribution',
            child: SizedBox(
              height: 200,
              child: stats.activeLoans == 0 && stats.loansInDefault == 0
                  ? const Center(child: Text('No loan data available', style: TextStyle(color: AppTheme.textSecondary)))
                  : PieChart(
                      PieChartData(
                        sectionsSpace: 3,
                        centerSpaceRadius: 40,
                        sections: [
                          PieChartSectionData(
                            value: stats.activeLoans.toDouble().clamp(0.1, double.infinity),
                            color: AppTheme.successColor,
                            title: '${stats.activeLoans}',
                            titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                            radius: 55,
                          ),
                          PieChartSectionData(
                            value: stats.loansInDefault.toDouble().clamp(0.1, double.infinity),
                            color: AppTheme.errorColor,
                            title: '${stats.loansInDefault}',
                            titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                            radius: 55,
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _CollectionsTab extends StatelessWidget {
  final DashboardState state;

  const _CollectionsTab({required this.state});

  @override
  Widget build(BuildContext context) {
    final stats = state.stats;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Collections Analytics',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 20),

          // Financial KPIs
          _MetricCard(
            title: 'Collection Summary',
            icon: Icons.payments,
            metrics: [
              _Metric(
                label: 'Total Disbursed',
                value: stats.totalDisbursed != null
                    ? Formatters.currency(stats.totalDisbursed!)
                    : 'N/A',
                color: AppTheme.primaryColor,
              ),
              _Metric(
                label: 'Total Collected',
                value: stats.totalCollected != null
                    ? Formatters.currency(stats.totalCollected!)
                    : 'N/A',
                color: AppTheme.successColor,
              ),
              _Metric(
                label: 'Collection Rate',
                value: stats.repaymentRate != null
                    ? '${stats.repaymentRate!.toStringAsFixed(1)}%'
                    : 'N/A',
                color: AppTheme.infoColor,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Collection Rate Gauge
          _ChartCard(
            title: 'Collection Performance',
            child: Center(
              child: SizedBox(
                height: 200,
                width: 200,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      height: 180,
                      width: 180,
                      child: CircularProgressIndicator(
                        value: (stats.repaymentRate ?? 0) / 100,
                        strokeWidth: 16,
                        backgroundColor: AppTheme.dividerColor,
                        valueColor: AlwaysStoppedAnimation(
                          (stats.repaymentRate ?? 0) >= 80
                              ? AppTheme.successColor
                              : (stats.repaymentRate ?? 0) >= 60
                                  ? AppTheme.warningColor
                                  : AppTheme.errorColor,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          stats.repaymentRate != null
                              ? '${stats.repaymentRate!.toStringAsFixed(0)}%'
                              : 'N/A',
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const Text(
                          'Collection Rate',
                          style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// Shared Widgets

class _ChartCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _ChartCard({required this.title, required this.child});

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
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final String value;

  const _LegendItem({required this.color, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary))),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _RateBar extends StatelessWidget {
  final String label;
  final double percent;
  final Color color;

  const _RateBar({required this.label, required this.percent, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
            Text(
              '${(percent * 100).toStringAsFixed(1)}%',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: percent.clamp(0.0, 1.0),
            minHeight: 10,
            backgroundColor: color.withValues(alpha: 0.1),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiTile({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<_Metric> metrics;

  const _MetricCard({required this.title, required this.icon, required this.metrics});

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
            blurRadius: 10,
            offset: const Offset(0, 3),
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
          const SizedBox(height: 16),
          ...metrics.map((m) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(m.label, style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
                    Text(
                      m.value,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: m.color),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

class _Metric {
  final String label;
  final String value;
  final Color color;

  const _Metric({required this.label, required this.value, required this.color});
}

