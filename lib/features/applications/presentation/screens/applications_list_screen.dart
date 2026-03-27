import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../providers/applications_provider.dart';

class ApplicationsListScreen extends ConsumerStatefulWidget {
  final String? initialStatus;
  const ApplicationsListScreen({super.key, this.initialStatus});

  @override
  ConsumerState<ApplicationsListScreen> createState() => _ApplicationsListScreenState();
}

class _ApplicationsListScreenState extends ConsumerState<ApplicationsListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _tabs = const ['All', 'Pending', 'Approved', 'Rejected', 'Docs Required'];
  final _statusMap = const {
    0: null,
    1: 'PENDING_REVIEW',
    2: 'APPROVED',
    3: 'REJECTED',
    4: 'ADDITIONAL_DOCS_REQUIRED',
  };

  @override
  void initState() {
    super.initState();
    int initialIndex = 0;
    if (widget.initialStatus != null) {
      final idx = _statusMap.entries
          .where((e) => e.value == widget.initialStatus)
          .firstOrNull
          ?.key;
      if (idx != null) initialIndex = idx;
    }
    _tabController = TabController(length: _tabs.length, vsync: this, initialIndex: initialIndex);
    _tabController.addListener(_onTabChanged);
    Future.microtask(() {
      ref.read(applicationsProvider.notifier).loadApplications(
        status: _statusMap[initialIndex],
        refresh: true,
      );
    });
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    ref.read(applicationsProvider.notifier).setFilter(_statusMap[_tabController.index]);
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(applicationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Applications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearchDialog(),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(applicationsProvider.notifier).refresh(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppTheme.secondaryColor,
          indicatorWeight: 3,
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
        ),
      ),
      body: state.isLoading && state.applications.isEmpty
          ? const LoadingWidget(message: 'Loading applications...')
          : state.errorMessage != null && state.applications.isEmpty
              ? ErrorRetryWidget(
                  message: state.errorMessage!,
                  onRetry: () => ref.read(applicationsProvider.notifier).refresh(),
                )
              : state.applications.isEmpty
                  ? const EmptyStateWidget(
                      icon: Icons.inbox_outlined,
                      title: 'No applications found',
                      subtitle: 'Applications matching this filter will appear here',
                    )
                  : RefreshIndicator(
                      onRefresh: () => ref.read(applicationsProvider.notifier).refresh(),
                      child: ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: state.applications.length + (state.hasMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index >= state.applications.length) {
                            if (state.hasMore && !state.isLoading) {
                              Future.microtask(() =>
                                  ref.read(applicationsProvider.notifier).loadApplications());
                            }
                            return const Padding(
                              padding: EdgeInsets.all(16),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }
                          return _ApplicationCard(
                            application: state.applications[index],
                          );
                        },
                      ),
                    ),
    );
  }

  void _showSearchDialog() {
    showSearch(
      context: context,
      delegate: _ApplicationSearchDelegate(ref),
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  final dynamic application;

  const _ApplicationCard({required this.application});

  @override
  Widget build(BuildContext context) {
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
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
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
              // Header row: Avatar + Name/App Number + Status
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                    child: Text(
                      Formatters.initials(application.effectiveCustomerName.isNotEmpty ? application.effectiveCustomerName : 'NA'),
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
                          application.effectiveCustomerName.isNotEmpty ? application.effectiveCustomerName : 'Unknown Customer',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        if (application.applicationNumber != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            application.applicationNumber!,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  StatusBadge(status: application.status ?? 'UNKNOWN'),
                ],
              ),
              const SizedBox(height: 10),

              // Customer details row
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  if (application.customerPhone != null)
                    _DetailChip(
                      icon: Icons.phone_outlined,
                      label: Formatters.phoneNumber(application.customerPhone!),
                    ),
                  if (application.customerEmail != null)
                    _DetailChip(
                      icon: Icons.email_outlined,
                      label: application.customerEmail!,
                    ),
                  if (application.nationalId != null)
                    _DetailChip(
                      icon: Icons.badge_outlined,
                      label: 'ID: ${application.nationalId!}',
                    ),
                ],
              ),

              const SizedBox(height: 10),
              const Divider(height: 1),
              const SizedBox(height: 10),

              // Vehicle & Finance info
              Row(
                children: [
                  const Icon(Icons.directions_car, size: 16, color: AppTheme.textSecondary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      application.vehicleDescription.isNotEmpty
                          ? application.vehicleDescription
                          : 'Vehicle not specified',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  // Vehicle price
                  if (application.vehiclePrice != null) ...[
                    const Icon(Icons.monetization_on_outlined, size: 14, color: AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      Formatters.compactCurrency(application.vehiclePrice!),
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                    const SizedBox(width: 16),
                  ],
                  // Date
                  if (application.createdDate != null) ...[
                    const Icon(Icons.calendar_today, size: 14, color: AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      Formatters.date(application.createdDate!),
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                  ],
                  const Spacer(),
                  // Risk score
                  if (application.riskScore != null)
                    RiskScoreBadge(score: application.riskScore!),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _DetailChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppTheme.textSecondary),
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

class _ApplicationSearchDelegate extends SearchDelegate<String> {
  final WidgetRef ref;

  _ApplicationSearchDelegate(this.ref);

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () => query = '',
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, ''),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchResults();
  }

  Widget _buildSearchResults() {
    final state = ref.watch(applicationsProvider);
    final filtered = state.applications.where((app) {
      final q = query.toLowerCase();
      return (app.effectiveCustomerName.toLowerCase().contains(q)) ||
          (app.effectiveCustomerEmail?.toLowerCase().contains(q) ?? false) ||
          (app.effectiveCustomerPhone?.contains(q) ?? false) ||
          (app.effectiveNationalId?.contains(q) ?? false) ||
          (app.vehicleDescription.toLowerCase().contains(q)) ||
          (app.applicationNumber?.toLowerCase().contains(q) ?? false);
    }).toList();

    if (query.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.search,
        title: 'Search Applications',
        subtitle: 'Search by name, email, phone, ID, or vehicle',
      );
    }

    if (filtered.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.search_off,
        title: 'No results found',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        return _ApplicationCard(application: filtered[index]);
      },
    );
  }
}
