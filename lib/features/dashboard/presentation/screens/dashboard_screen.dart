import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/stat_card.dart';
import '../../../applications/data/models/application_model.dart';
import '../providers/dashboard_provider.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(dashboardProvider.notifier).loadDashboard());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dashboardProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('AutoSure Admin', style: TextStyle(fontSize: 18)),
            Text(
              'HP Vehicle Financing Platform',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w400, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push('/notifications'),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(dashboardProvider.notifier).loadDashboard(),
          ),
        ],
      ),
      body: state.isLoading && state.recentApplications.isEmpty
          ? const LoadingWidget(message: 'Loading dashboard...')
          : state.errorMessage != null && state.recentApplications.isEmpty
              ? ErrorRetryWidget(
                  message: state.errorMessage!,
                  onRetry: () => ref.read(dashboardProvider.notifier).loadDashboard(),
                )
              : RefreshIndicator(
                  onRefresh: () => ref.read(dashboardProvider.notifier).loadDashboard(),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildGreeting(),
                        const SizedBox(height: 20),
                        _buildStatsGrid(state),
                        const SizedBox(height: 24),
                        _buildApplicationChart(state),
                        const SizedBox(height: 24),
                        _buildLoanOverview(state),
                        const SizedBox(height: 24),
                        _buildQuickActions(),
                        const SizedBox(height: 24),
                        _buildRecentApplications(state),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildGreeting() {
    final hour = DateTime.now().hour;
    String greeting;
    IconData greetIcon;
    if (hour < 12) {
      greeting = 'Good Morning';
      greetIcon = Icons.wb_sunny_outlined;
    } else if (hour < 17) {
      greeting = 'Good Afternoon';
      greetIcon = Icons.wb_sunny;
    } else {
      greeting = 'Good Evening';
      greetIcon = Icons.nights_stay_outlined;
    }

    return Row(
      children: [
        Icon(greetIcon, color: AppTheme.secondaryColor, size: 28),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$greeting 👋',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const Text(
                'Here\'s your platform overview for today',
                style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(DashboardState state) {
    final stats = state.stats;
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.55,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        StatCard(
          title: 'Total Applications',
          value: '${stats.totalApplicationsToday}',
          icon: Icons.description,
          color: AppTheme.infoColor,
          subtitle: 'Today',
          onTap: () => context.go('/applications'),
        ),
        StatCard(
          title: 'Pending Review',
          value: '${stats.pendingApplications}',
          icon: Icons.hourglass_empty,
          color: AppTheme.warningColor,
          subtitle: 'Needs attention',
          onTap: () => context.go('/applications?status=PENDING_REVIEW'),
        ),
        StatCard(
          title: 'Approved',
          value: '${stats.approvedApplications}',
          icon: Icons.check_circle_outline,
          color: AppTheme.successColor,
          subtitle: stats.approvalRate != null
              ? '${stats.approvalRate!.toStringAsFixed(1)}% rate'
              : null,
          onTap: () => context.go('/applications?status=APPROVED'),
        ),
        StatCard(
          title: 'Rejected',
          value: '${stats.rejectedApplications}',
          icon: Icons.cancel_outlined,
          color: AppTheme.errorColor,
          onTap: () => context.go('/applications?status=REJECTED'),
        ),
        StatCard(
          title: 'Active Loans',
          value: '${stats.activeLoans}',
          icon: Icons.account_balance,
          color: AppTheme.primaryColor,
          onTap: () => context.go('/loans'),
        ),
        StatCard(
          title: 'In Default',
          value: '${stats.loansInDefault}',
          icon: Icons.warning_amber,
          color: stats.loansInDefault > 0 ? AppTheme.errorColor : AppTheme.textSecondary,
          subtitle: stats.loansInDefault > 0 ? 'Action required' : 'No defaults',
          onTap: () => context.go('/loans?filter=default'),
        ),
      ],
    );
  }

  Widget _buildApplicationChart(DashboardState state) {
    final stats = state.stats;
    final pending = stats.pendingApplications;
    final approved = stats.approvedApplications;
    final rejected = stats.rejectedApplications;

    if (pending == 0 && approved == 0 && rejected == 0) {
      return _buildSectionContainer(
        title: 'Application Distribution',
        icon: Icons.pie_chart_outline,
        child: const Padding(
          padding: EdgeInsets.all(24),
          child: Center(
            child: Text(
              'No application data to display',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ),
        ),
      );
    }

    return _buildSectionContainer(
      title: 'Application Distribution',
      icon: Icons.pie_chart_outline,
      child: SizedBox(
        height: 200,
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 36,
                  sections: [
                    PieChartSectionData(
                      value: pending.toDouble().clamp(0.1, double.infinity),
                      color: AppTheme.warningColor,
                      title: '$pending',
                      titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                      radius: 50,
                    ),
                    PieChartSectionData(
                      value: approved.toDouble().clamp(0.1, double.infinity),
                      color: AppTheme.successColor,
                      title: '$approved',
                      titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                      radius: 50,
                    ),
                    PieChartSectionData(
                      value: rejected.toDouble().clamp(0.1, double.infinity),
                      color: AppTheme.errorColor,
                      title: '$rejected',
                      titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                      radius: 50,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _LegendItem(color: AppTheme.warningColor, label: 'Pending', value: '$pending'),
                  const SizedBox(height: 12),
                  _LegendItem(color: AppTheme.successColor, label: 'Approved', value: '$approved'),
                  const SizedBox(height: 12),
                  _LegendItem(color: AppTheme.errorColor, label: 'Rejected', value: '$rejected'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoanOverview(DashboardState state) {
    final stats = state.stats;
    return _buildSectionContainer(
      title: 'Loan Overview',
      icon: Icons.account_balance_outlined,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _MiniStatTile(
                  label: 'Active Loans',
                  value: '${stats.activeLoans}',
                  icon: Icons.trending_up,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MiniStatTile(
                  label: 'In Default',
                  value: '${stats.loansInDefault}',
                  icon: Icons.trending_down,
                  color: stats.loansInDefault > 0 ? AppTheme.errorColor : AppTheme.successColor,
                ),
              ),
            ],
          ),
          if (stats.approvalRate != null || stats.defaultRate != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                if (stats.approvalRate != null)
                  Expanded(
                    child: _MiniStatTile(
                      label: 'Approval Rate',
                      value: '${stats.approvalRate!.toStringAsFixed(1)}%',
                      icon: Icons.check_circle,
                      color: AppTheme.successColor,
                    ),
                  ),
                if (stats.approvalRate != null && stats.defaultRate != null)
                  const SizedBox(width: 12),
                if (stats.defaultRate != null)
                  Expanded(
                    child: _MiniStatTile(
                      label: 'Default Rate',
                      value: '${stats.defaultRate!.toStringAsFixed(1)}%',
                      icon: Icons.warning,
                      color: AppTheme.errorColor,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _QuickActionChip(icon: Icons.rate_review, label: 'Review Pending', color: AppTheme.warningColor, onTap: () => context.go('/applications?status=PENDING_REVIEW')),
              const SizedBox(width: 10),
              _QuickActionChip(icon: Icons.directions_car, label: 'Add Vehicle', color: AppTheme.primaryColor, onTap: () => context.go('/vehicles')),
              const SizedBox(width: 10),
              _QuickActionChip(icon: Icons.payment, label: 'View Loans', color: AppTheme.infoColor, onTap: () => context.go('/loans')),
              const SizedBox(width: 10),
              _QuickActionChip(icon: Icons.notifications_active, label: 'Send Alert', color: AppTheme.secondaryColor, onTap: () => context.push('/notifications')),
              const SizedBox(width: 10),
              _QuickActionChip(icon: Icons.assessment, label: 'Reports', color: Colors.purple, onTap: () => context.push('/reports')),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecentApplications(DashboardState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: 'Recent Applications', onViewAll: () => context.go('/applications')),
        if (state.recentApplications.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
            child: const Center(child: Text('No recent applications', style: TextStyle(color: AppTheme.textSecondary))),
          )
        else
          ...state.recentApplications.map((app) => _RecentApplicationTile(application: app)),
      ],
    );
  }

  Widget _buildSectionContainer({required String title, required IconData icon, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 20, color: AppTheme.primaryColor),
            const SizedBox(width: 8),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
          ]),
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
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 8),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary))),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _MiniStatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MiniStatTile({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
                Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionChip({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 8),
              Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentApplicationTile extends StatelessWidget {
  final ApplicationModel application;

  const _RecentApplicationTile({required this.application});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        onTap: () {
          if (application.id != null) {
            context.push('/applications/${application.id}');
          }
        },
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
          child: Text(
            Formatters.initials(application.effectiveCustomerName.isNotEmpty ? application.effectiveCustomerName : 'NA'),
            style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ),
        title: Text(
          application.effectiveCustomerName.isNotEmpty ? application.effectiveCustomerName : 'Unknown',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          application.vehicleDescription.isNotEmpty ? application.vehicleDescription : 'Vehicle not specified',
          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            StatusBadge(status: application.status ?? 'UNKNOWN'),
            if (application.createdDate != null) ...[
              const SizedBox(height: 4),
              Text(Formatters.timeSince(application.createdDate!), style: const TextStyle(fontSize: 10, color: AppTheme.textHint)),
            ],
          ],
        ),
      ),
    );
  }
}
