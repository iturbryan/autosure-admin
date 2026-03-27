import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../data/models/customer_model.dart';
import '../providers/customers_provider.dart';

class CustomersListScreen extends ConsumerStatefulWidget {
  const CustomersListScreen({super.key});

  @override
  ConsumerState<CustomersListScreen> createState() => _CustomersListScreenState();
}

class _CustomersListScreenState extends ConsumerState<CustomersListScreen> {
  final _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(customersProvider.notifier).loadCustomers(refresh: true));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(customersProvider);

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Search customers...',
                  hintStyle: TextStyle(color: Colors.white60),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
                onChanged: (q) => ref.read(customersProvider.notifier).search(q),
              )
            : const Text('Customers'),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  ref.read(customersProvider.notifier).search('');
                }
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(customersProvider.notifier).refresh(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Summary Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: AppTheme.surfaceColor,
            child: Row(
              children: [
                Icon(Icons.people, size: 18, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  '${state.filteredCustomers.length} customers',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const Spacer(),
                if (state.isLoading)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
          ),
          // Customer List
          Expanded(
            child: state.isLoading && state.customers.isEmpty
                ? const LoadingWidget(message: 'Loading customers...')
                : state.errorMessage != null && state.customers.isEmpty
                    ? ErrorRetryWidget(
                        message: state.errorMessage!,
                        onRetry: () => ref.read(customersProvider.notifier).refresh(),
                      )
                    : state.filteredCustomers.isEmpty
                        ? EmptyStateWidget(
                            icon: Icons.people_outline,
                            title: _isSearching ? 'No customers found' : 'No customers yet',
                            subtitle: _isSearching
                                ? 'Try a different search term'
                                : 'Customers will appear here after registration',
                          )
                        : RefreshIndicator(
                            onRefresh: () => ref.read(customersProvider.notifier).refresh(),
                            child: ListView.builder(
                              padding: const EdgeInsets.all(12),
                              itemCount: state.filteredCustomers.length +
                                  (state.hasMore && !_isSearching ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index >= state.filteredCustomers.length) {
                                  if (state.hasMore && !state.isLoading) {
                                    Future.microtask(() =>
                                        ref.read(customersProvider.notifier).loadCustomers());
                                  }
                                  return const Padding(
                                    padding: EdgeInsets.all(16),
                                    child: Center(child: CircularProgressIndicator()),
                                  );
                                }
                                return _CustomerCard(
                                  customer: state.filteredCustomers[index],
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}

class _CustomerCard extends StatelessWidget {
  final CustomerModel customer;

  const _CustomerCard({required this.customer});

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
          if (customer.id != null) {
            context.push('/customers/${customer.id}');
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
                    radius: 24,
                    backgroundColor: customer.isFullyVerified
                        ? AppTheme.successColor.withValues(alpha: 0.1)
                        : AppTheme.warningColor.withValues(alpha: 0.1),
                    child: Text(
                      customer.fullName.isNotEmpty
                          ? Formatters.initials(customer.fullName)
                          : '?',
                      style: TextStyle(
                        color: customer.isFullyVerified
                            ? AppTheme.successColor
                            : AppTheme.warningColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customer.fullName.isNotEmpty ? customer.fullName : 'Unknown',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          customer.email ?? customer.phoneNumber ?? 'No contact',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(
                    status: customer.isFullyVerified ? 'VERIFIED' : customer.kycStatus ?? 'PENDING',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  _InfoChip(
                    icon: Icons.phone,
                    label: customer.phoneNumber != null
                        ? Formatters.phoneNumber(customer.phoneNumber!)
                        : 'N/A',
                    verified: customer.phoneVerified ?? false,
                  ),
                  const Spacer(),
                  _InfoChip(
                    icon: Icons.badge,
                    label: customer.nationalId ?? 'N/A',
                    verified: false,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  // Verification indicators
                  _VerificationDot(
                    label: 'Phone',
                    verified: customer.phoneVerified ?? false,
                  ),
                  const SizedBox(width: 12),
                  _VerificationDot(
                    label: 'Email',
                    verified: customer.emailVerified ?? false,
                  ),
                  const SizedBox(width: 12),
                  _VerificationDot(
                    label: 'KRA',
                    verified: customer.kraVerified ?? false,
                  ),
                  const Spacer(),
                  if (customer.createdDate != null)
                    Text(
                      Formatters.timeSince(customer.createdDate!),
                      style: const TextStyle(fontSize: 11, color: AppTheme.textHint),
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

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool verified;

  const _InfoChip({required this.icon, required this.label, this.verified = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppTheme.textSecondary),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        ),
        if (verified) ...[
          const SizedBox(width: 4),
          const Icon(Icons.verified, size: 14, color: AppTheme.successColor),
        ],
      ],
    );
  }
}

class _VerificationDot extends StatelessWidget {
  final String label;
  final bool verified;

  const _VerificationDot({required this.label, required this.verified});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: verified ? AppTheme.successColor : AppTheme.textHint,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: verified ? AppTheme.successColor : AppTheme.textSecondary,
            fontWeight: verified ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}

