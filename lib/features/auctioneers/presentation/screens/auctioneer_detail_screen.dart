import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../data/auctioneer_service.dart';
import '../../data/models/auctioneer_model.dart';
import '../providers/auctioneers_provider.dart';

class AuctioneerDetailScreen extends ConsumerStatefulWidget {
  final String auctioneerId;
  const AuctioneerDetailScreen({super.key, required this.auctioneerId});

  @override
  ConsumerState<AuctioneerDetailScreen> createState() =>
      _AuctioneerDetailScreenState();
}

class _AuctioneerDetailScreenState
    extends ConsumerState<AuctioneerDetailScreen> {
  AuctioneerModel? _auctioneer;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final service = ref.read(auctioneerServiceProvider);
      final response = await service.getAuctioneerById(widget.auctioneerId);
      final data = response['data'] ?? response;
      if (data is Map<String, dynamic>) {
        setState(() {
          _auctioneer = AuctioneerModel.fromJson(data);
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
          _error = 'Auctioneer not found';
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_auctioneer?.fullName ?? 'Auctioneer Details'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
          if (_auctioneer != null)
            PopupMenuButton<String>(
              onSelected: _handleAction,
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(
                  value: 'toggle',
                  child: Text(
                      _auctioneer!.isActive ? 'Deactivate' : 'Activate'),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete',
                      style: TextStyle(color: AppTheme.errorColor)),
                ),
              ],
            ),
        ],
      ),
      body: _isLoading
          ? const LoadingWidget(message: 'Loading auctioneer...')
          : _error != null
              ? ErrorRetryWidget(message: _error!, onRetry: _load)
              : _auctioneer == null
                  ? const EmptyStateWidget(
                      icon: Icons.error, title: 'Auctioneer not found')
                  : _buildContent(),
    );
  }

  Widget _buildContent() {
    final a = _auctioneer!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Hero card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  a.isActive ? AppTheme.primaryDark : Colors.grey.shade600,
                  a.isActive ? AppTheme.primaryColor : Colors.grey.shade400,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: Colors.white24,
                  child: Text(
                    a.initials,
                    style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                ),
                const SizedBox(height: 12),
                Text(a.fullName,
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
                const SizedBox(height: 6),
                Text(a.companyName ?? 'No company',
                    style:
                        const TextStyle(fontSize: 15, color: Colors.white70)),
                const SizedBox(height: 12),
                StatusBadge(status: a.statusLabel),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Quick actions
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  icon: a.isActive
                      ? Icons.toggle_off_outlined
                      : Icons.toggle_on_outlined,
                  label: a.isActive ? 'Deactivate' : 'Activate',
                  color: a.isActive
                      ? AppTheme.warningColor
                      : AppTheme.successColor,
                  onTap: _toggleActive,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ActionButton(
                  icon: Icons.edit_outlined,
                  label: 'Edit',
                  color: AppTheme.infoColor,
                  onTap: _showEditSheet,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ActionButton(
                  icon: Icons.delete_outline,
                  label: 'Delete',
                  color: AppTheme.errorColor,
                  onTap: _deleteAuctioneer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Personal info
          _buildSection('Personal Information', Icons.person_outline, [
            InfoRow(label: 'First Name', value: a.firstName ?? 'N/A'),
            InfoRow(label: 'Last Name', value: a.lastName ?? 'N/A'),
            InfoRow(label: 'Email', value: a.email ?? 'N/A'),
            InfoRow(
              label: 'Phone',
              value: a.phoneNumber != null
                  ? Formatters.phoneNumber(a.phoneNumber!)
                  : 'N/A',
            ),
          ]),
          const SizedBox(height: 12),

          // Business info
          _buildSection('Business Information', Icons.business_outlined, [
            InfoRow(label: 'Company', value: a.companyName ?? 'N/A'),
            InfoRow(label: 'License No.', value: a.licenseNumber ?? 'N/A'),
            InfoRow(label: 'Address', value: a.address ?? 'N/A'),
          ]),
          const SizedBox(height: 12),

          // Account info
          _buildSection('Account Information', Icons.info_outline, [
            InfoRow(
              label: 'Status',
              value: a.statusLabel,
              valueColor:
                  a.isActive ? AppTheme.successColor : AppTheme.errorColor,
            ),
            if (a.createdDate != null)
              InfoRow(
                  label: 'Created',
                  value: Formatters.dateTime(a.createdDate!)),
            if (a.updatedDate != null)
              InfoRow(
                  label: 'Last Updated',
                  value: Formatters.dateTime(a.updatedDate!)),
            if (a.user != null) ...[
              InfoRow(
                  label: 'Linked User',
                  value: a.user!.displayName ?? 'N/A'),
              InfoRow(
                  label: 'User Role', value: a.user!.role ?? 'N/A'),
            ],
          ]),
          const SizedBox(height: 24),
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
          Row(children: [
            Icon(icon, size: 20, color: AppTheme.primaryColor),
            const SizedBox(width: 8),
            Text(title,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  void _handleAction(String action) {
    switch (action) {
      case 'edit':
        _showEditSheet();
        break;
      case 'toggle':
        _toggleActive();
        break;
      case 'delete':
        _deleteAuctioneer();
        break;
    }
  }

  Future<void> _toggleActive() async {
    final a = _auctioneer!;
    final confirm = await AppHelpers.showConfirmDialog(
      context,
      title: a.isActive ? 'Deactivate Auctioneer' : 'Activate Auctioneer',
      message: a.isActive
          ? 'Are you sure you want to deactivate ${a.fullName}?'
          : 'Are you sure you want to activate ${a.fullName}?',
      confirmText: a.isActive ? 'Deactivate' : 'Activate',
      confirmColor: a.isActive ? AppTheme.warningColor : AppTheme.successColor,
    );
    if (confirm != true || !mounted) return;

    final success = await ref
        .read(auctioneersProvider.notifier)
        .toggleActive(widget.auctioneerId);
    if (mounted) {
      if (success) {
        AppHelpers.showSnackBar(context,
            'Auctioneer ${a.isActive ? "deactivated" : "activated"} successfully');
        _load();
      } else {
        AppHelpers.showSnackBar(context, 'Failed to update status',
            isError: true);
      }
    }
  }

  Future<void> _deleteAuctioneer() async {
    final confirm = await AppHelpers.showConfirmDialog(
      context,
      title: 'Delete Auctioneer',
      message:
          'Are you sure you want to permanently delete ${_auctioneer!.fullName}?',
      confirmText: 'Delete',
      confirmColor: AppTheme.errorColor,
    );
    if (confirm != true || !mounted) return;

    final success = await ref
        .read(auctioneersProvider.notifier)
        .deleteAuctioneer(widget.auctioneerId);
    if (mounted) {
      if (success) {
        AppHelpers.showSnackBar(context, 'Auctioneer deleted');
        Navigator.pop(context);
      } else {
        AppHelpers.showSnackBar(context, 'Failed to delete auctioneer',
            isError: true);
      }
    }
  }

  void _showEditSheet() {
    final a = _auctioneer!;
    final formKey = GlobalKey<FormState>();
    final firstNameCtrl = TextEditingController(text: a.firstName ?? '');
    final lastNameCtrl = TextEditingController(text: a.lastName ?? '');
    final emailCtrl = TextEditingController(text: a.email ?? '');
    final phoneCtrl = TextEditingController(text: a.phoneNumber ?? '');
    final companyCtrl = TextEditingController(text: a.companyName ?? '');
    final licenseCtrl = TextEditingController(text: a.licenseNumber ?? '');
    final addressCtrl = TextEditingController(text: a.address ?? '');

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
                      const Text('Edit Auctioneer',
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: firstNameCtrl,
                          decoration: const InputDecoration(
                              labelText: 'First Name *',
                              prefixIcon: Icon(Icons.person_outline)),
                          validator: (v) =>
                              v?.isEmpty ?? true ? 'Required' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: lastNameCtrl,
                          decoration: const InputDecoration(
                              labelText: 'Last Name *',
                              prefixIcon: Icon(Icons.person_outline)),
                          validator: (v) =>
                              v?.isEmpty ?? true ? 'Required' : null,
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
                        prefixIcon: Icon(Icons.email_outlined)),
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
                        labelText: 'Phone *',
                        prefixIcon: Icon(Icons.phone_outlined)),
                    validator: (v) =>
                        v?.isEmpty ?? true ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: companyCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Company Name *',
                        prefixIcon: Icon(Icons.business_outlined)),
                    validator: (v) =>
                        v?.isEmpty ?? true ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: licenseCtrl,
                    decoration: const InputDecoration(
                        labelText: 'License Number *',
                        prefixIcon: Icon(Icons.badge_outlined)),
                    validator: (v) =>
                        v?.isEmpty ?? true ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: addressCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Address',
                        prefixIcon: Icon(Icons.location_on_outlined)),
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
                          'address': addressCtrl.text.trim(),
                        };
                        Navigator.pop(ctx);
                        final success = await ref
                            .read(auctioneersProvider.notifier)
                            .updateAuctioneer(widget.auctioneerId, data);
                        if (mounted) {
                          if (success) {
                            AppHelpers.showSnackBar(
                                context, 'Auctioneer updated successfully');
                            _load();
                          } else {
                            AppHelpers.showSnackBar(
                                context, 'Failed to update auctioneer',
                                isError: true);
                          }
                        }
                      }
                    },
                    child: const Text('Save Changes'),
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

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
