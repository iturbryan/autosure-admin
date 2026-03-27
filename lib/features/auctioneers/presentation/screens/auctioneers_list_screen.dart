import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../data/models/auctioneer_model.dart';
import '../providers/auctioneers_provider.dart';

class AuctioneersListScreen extends ConsumerStatefulWidget {
  const AuctioneersListScreen({super.key});

  @override
  ConsumerState<AuctioneersListScreen> createState() => _AuctioneersListScreenState();
}

class _AuctioneersListScreenState extends ConsumerState<AuctioneersListScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(auctioneersProvider.notifier).loadAuctioneers(refresh: true);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(auctioneersProvider);
    final auctioneers = state.filteredAuctioneers;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Auctioneers'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(auctioneersProvider.notifier).refresh(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateSheet(context),
        icon: const Icon(Icons.person_add),
        label: const Text('Add Auctioneer'),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by name, email, company, license...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(auctioneersProvider.notifier).search('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onChanged: (v) {
                ref.read(auctioneersProvider.notifier).search(v);
                setState(() {});
              },
            ),
          ),

          // Filter chips
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Row(
              children: [
                _FilterChip(
                  label: 'All (${state.auctioneers.length})',
                  selected: state.filter == AuctioneerFilter.all,
                  onTap: () => ref
                      .read(auctioneersProvider.notifier)
                      .setFilter(AuctioneerFilter.all),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Active (${state.activeCount})',
                  selected: state.filter == AuctioneerFilter.active,
                  selectedColor: AppTheme.successColor,
                  onTap: () => ref
                      .read(auctioneersProvider.notifier)
                      .setFilter(AuctioneerFilter.active),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Inactive (${state.inactiveCount})',
                  selected: state.filter == AuctioneerFilter.inactive,
                  selectedColor: AppTheme.textSecondary,
                  onTap: () => ref
                      .read(auctioneersProvider.notifier)
                      .setFilter(AuctioneerFilter.inactive),
                ),
              ],
            ),
          ),

          // Count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Text(
                  '${auctioneers.length} result${auctioneers.length != 1 ? 's' : ''}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // List
          Expanded(
            child: _buildList(auctioneers, state.isLoading, state.errorMessage),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<AuctioneerModel> items, bool isLoading, String? error) {
    if (isLoading && items.isEmpty) {
      return const LoadingWidget(message: 'Loading auctioneers...');
    }
    if (error != null && items.isEmpty) {
      return ErrorRetryWidget(
        message: error,
        onRetry: () => ref.read(auctioneersProvider.notifier).refresh(),
      );
    }
    if (items.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.gavel_outlined,
        title: 'No auctioneers found',
        subtitle: 'Add an auctioneer or adjust your search',
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(auctioneersProvider.notifier).refresh(),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 80),
        itemCount: items.length,
        itemBuilder: (context, index) => _AuctioneerCard(
          auctioneer: items[index],
          onTap: () => context.push('/auctioneers/${items[index].id}'),
          onToggle: () => _toggleAuctioneer(items[index]),
        ),
      ),
    );
  }

  Future<void> _toggleAuctioneer(AuctioneerModel auctioneer) async {
    final confirm = await AppHelpers.showConfirmDialog(
      context,
      title: auctioneer.isActive ? 'Deactivate Auctioneer' : 'Activate Auctioneer',
      message: auctioneer.isActive
          ? 'Are you sure you want to deactivate ${auctioneer.fullName}?'
          : 'Are you sure you want to activate ${auctioneer.fullName}?',
      confirmText: auctioneer.isActive ? 'Deactivate' : 'Activate',
      confirmColor: auctioneer.isActive ? AppTheme.warningColor : AppTheme.successColor,
    );
    if (confirm != true || !mounted) return;

    final success = await ref
        .read(auctioneersProvider.notifier)
        .toggleActive(auctioneer.id!);
    if (mounted) {
      if (success) {
        AppHelpers.showSnackBar(context,
            'Auctioneer ${auctioneer.isActive ? "deactivated" : "activated"} successfully');
      } else {
        AppHelpers.showSnackBar(context, 'Failed to update status', isError: true);
      }
    }
  }

  void _showCreateSheet(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final firstNameCtrl = TextEditingController();
    final lastNameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final companyCtrl = TextEditingController();
    final licenseCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Create Auctioneer',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'A user account with AUCTIONEER role will be created automatically.',
                    style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: firstNameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'First Name *',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: lastNameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Last Name *',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email *',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Required';
                      if (!v.contains('@')) return 'Invalid email';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number *',
                      prefixIcon: Icon(Icons.phone_outlined),
                      hintText: '+254...',
                    ),
                    validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: companyCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Company Name *',
                      prefixIcon: Icon(Icons.business_outlined),
                    ),
                    validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: licenseCtrl,
                    decoration: const InputDecoration(
                      labelText: 'License Number *',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                    validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: addressCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Address',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: passwordCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password (optional)',
                      prefixIcon: Icon(Icons.lock_outline),
                      hintText: 'Leave empty for default',
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () async {
                      if (formKey.currentState?.validate() ?? false) {
                        final data = {
                          'first_name': firstNameCtrl.text.trim(),
                          'last_name': lastNameCtrl.text.trim(),
                          'email': emailCtrl.text.trim(),
                          'phone_number': phoneCtrl.text.trim(),
                          'company_name': companyCtrl.text.trim(),
                          'license_number': licenseCtrl.text.trim(),
                          if (addressCtrl.text.trim().isNotEmpty)
                            'address': addressCtrl.text.trim(),
                          if (passwordCtrl.text.isNotEmpty)
                            'password': passwordCtrl.text,
                        };
                        Navigator.pop(ctx);
                        final success = await ref
                            .read(auctioneersProvider.notifier)
                            .createAuctioneer(data);
                        if (success && context.mounted) {
                          AppHelpers.showSnackBar(context, 'Auctioneer created successfully');
                        } else if (context.mounted) {
                          AppHelpers.showSnackBar(context, 'Failed to create auctioneer',
                              isError: true);
                        }
                      }
                    },
                    child: const Text('Create Auctioneer'),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color? selectedColor;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    this.selectedColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selectedColor ?? AppTheme.primaryColor;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.12) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color.withValues(alpha: 0.5) : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? color : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _AuctioneerCard extends StatelessWidget {
  final AuctioneerModel auctioneer;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  const _AuctioneerCard({
    required this.auctioneer,
    required this.onTap,
    required this.onToggle,
  });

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
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: auctioneer.isActive
                        ? AppTheme.secondaryColor.withValues(alpha: 0.15)
                        : Colors.grey.shade200,
                    child: Text(
                      auctioneer.initials,
                      style: TextStyle(
                        color: auctioneer.isActive
                            ? AppTheme.secondaryColor
                            : AppTheme.textSecondary,
                        fontWeight: FontWeight.w700,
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
                          auctioneer.fullName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          auctioneer.companyName ?? 'No company',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(status: auctioneer.statusLabel),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  _InfoChip(
                    icon: Icons.badge_outlined,
                    label: auctioneer.licenseNumber ?? 'N/A',
                  ),
                  const SizedBox(width: 16),
                  if (auctioneer.phoneNumber != null)
                    Expanded(
                      child: _InfoChip(
                        icon: Icons.phone_outlined,
                        label: auctioneer.phoneNumber!,
                      ),
                    ),
                  // Quick toggle button
                  GestureDetector(
                    onTap: onToggle,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: auctioneer.isActive
                            ? AppTheme.warningColor.withValues(alpha: 0.1)
                            : AppTheme.successColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            auctioneer.isActive
                                ? Icons.toggle_off_outlined
                                : Icons.toggle_on_outlined,
                            size: 14,
                            color: auctioneer.isActive
                                ? AppTheme.warningColor
                                : AppTheme.successColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            auctioneer.isActive ? 'Deactivate' : 'Activate',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: auctioneer.isActive
                                  ? AppTheme.warningColor
                                  : AppTheme.successColor,
                            ),
                          ),
                        ],
                      ),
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

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppTheme.textSecondary),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

