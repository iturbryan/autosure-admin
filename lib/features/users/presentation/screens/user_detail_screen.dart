import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../data/user_service.dart';
import '../../data/models/user_model.dart';
import '../providers/users_provider.dart';

class UserDetailScreen extends ConsumerStatefulWidget {
  final String userId;
  const UserDetailScreen({super.key, required this.userId});

  @override
  ConsumerState<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends ConsumerState<UserDetailScreen> {
  UserModel? _user;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final service = ref.read(userServiceProvider);
      final response = await service.getUserById(widget.userId);
      final data = response['data'] ?? response;
      if (data is Map<String, dynamic>) {
        setState(() {
          _user = UserModel.fromJson(data);
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
          _error = 'User not found';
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
        title: Text(_user?.fullName ?? 'User Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadUser,
          ),
          if (_user != null)
            PopupMenuButton<String>(
              onSelected: _handleAction,
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit User')),
                const PopupMenuItem(value: 'role', child: Text('Change Role')),
                const PopupMenuItem(value: 'reset_password', child: Text('Reset Password')),
                if (_user!.isLocked)
                  const PopupMenuItem(value: 'unlock', child: Text('Unlock Account')),
                PopupMenuItem(
                  value: 'toggle_status',
                  child: Text(
                    _user!.isActive ? 'Disable User' : 'Enable User',
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete User', style: TextStyle(color: AppTheme.errorColor)),
                ),
              ],
            ),
        ],
      ),
      body: _isLoading
          ? const LoadingWidget(message: 'Loading user...')
          : _error != null
              ? ErrorRetryWidget(message: _error!, onRetry: _loadUser)
              : _user == null
                  ? const EmptyStateWidget(icon: Icons.error, title: 'User not found')
                  : _buildContent(),
    );
  }

  Widget _buildContent() {
    final u = _user!;
    final roleColor = _roleColor(u.effectiveRole);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // User Hero Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryDark, AppTheme.primaryColor],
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
                    _initials(u),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  u.fullName.isNotEmpty ? u.fullName : 'Unnamed User',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  u.email ?? 'No email',
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    StatusBadge(status: u.statusLabel),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: roleColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: roleColor.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        u.displayRole,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Quick Actions
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  icon: u.isActive ? Icons.block : Icons.check_circle_outline,
                  label: u.isActive ? 'Disable' : 'Enable',
                  color: u.isActive ? AppTheme.warningColor : AppTheme.successColor,
                  onTap: () => _toggleStatus(),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ActionButton(
                  icon: Icons.lock_reset,
                  label: 'Reset Pass',
                  color: AppTheme.infoColor,
                  onTap: () => _resetPassword(),
                ),
              ),
              if (u.isLocked) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: _ActionButton(
                    icon: Icons.lock_open,
                    label: 'Unlock',
                    color: AppTheme.secondaryColor,
                    onTap: () => _unlockAccount(),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),

          // Personal Info
          _buildSection('Personal Information', Icons.person_outline, [
            InfoRow(label: 'Display Name', value: u.fullName.isNotEmpty ? u.fullName : 'N/A'),
            InfoRow(label: 'Email', value: u.email ?? 'N/A'),
          ]),
          const SizedBox(height: 12),

          // Account Info
          _buildSection('Account Information', Icons.security_outlined, [
            InfoRow(
              label: 'Role',
              value: u.displayRole,
              valueColor: roleColor,
            ),
            InfoRow(
              label: 'Status',
              value: u.statusLabel,
              valueColor: u.isActive ? AppTheme.successColor : AppTheme.errorColor,
            ),
            if (u.customerId != null)
              InfoRow(label: 'Customer ID', value: u.customerId!),
            if (u.branchId != null)
              InfoRow(label: 'Branch ID', value: u.branchId!),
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

  void _handleAction(String action) {
    switch (action) {
      case 'edit':
        _showEditSheet();
        break;
      case 'role':
        _showChangeRoleDialog();
        break;
      case 'reset_password':
        _resetPassword();
        break;
      case 'unlock':
        _unlockAccount();
        break;
      case 'toggle_status':
        _toggleStatus();
        break;
      case 'delete':
        _deleteUser();
        break;
    }
  }

  void _toggleStatus() async {
    final u = _user!;
    final action = u.isActive ? 'disable' : 'enable';
    final confirmed = await AppHelpers.showConfirmDialog(
      context,
      title: '${u.isActive ? 'Disable' : 'Enable'} User',
      message: 'Are you sure you want to $action ${u.fullName}?',
      confirmText: u.isActive ? 'Disable' : 'Enable',
      confirmColor: u.isActive ? AppTheme.warningColor : AppTheme.successColor,
    );
    if (confirmed == true && mounted) {
      final success = await ref
          .read(usersProvider.notifier)
          .toggleUserStatus(u.id!, !u.isActive);
      if (mounted) {
        if (success) {
          AppHelpers.showSnackBar(context, 'User ${action}d successfully');
          _loadUser();
        } else {
          AppHelpers.showSnackBar(context, 'Failed to $action user', isError: true);
        }
      }
    }
  }

  void _resetPassword() async {
    final confirmed = await AppHelpers.showConfirmDialog(
      context,
      title: 'Reset Password',
      message: 'This will send a password reset to ${_user!.email}. Continue?',
      confirmText: 'Reset',
      confirmColor: AppTheme.infoColor,
    );
    if (confirmed == true && mounted) {
      final success = await ref.read(usersProvider.notifier).resetPassword(_user!.id!);
      if (mounted) {
        if (success) {
          AppHelpers.showSnackBar(context, 'Password reset sent');
        } else {
          AppHelpers.showSnackBar(context, 'Failed to reset password', isError: true);
        }
      }
    }
  }

  void _unlockAccount() async {
    final confirmed = await AppHelpers.showConfirmDialog(
      context,
      title: 'Unlock Account',
      message: 'Unlock the account for ${_user!.fullName}?',
      confirmText: 'Unlock',
    );
    if (confirmed == true && mounted) {
      final success = await ref.read(usersProvider.notifier).unlockUser(_user!.id!);
      if (mounted) {
        if (success) {
          AppHelpers.showSnackBar(context, 'Account unlocked');
          _loadUser();
        } else {
          AppHelpers.showSnackBar(context, 'Failed to unlock account', isError: true);
        }
      }
    }
  }

  void _deleteUser() async {
    final confirmed = await AppHelpers.showConfirmDialog(
      context,
      title: 'Delete User',
      message: 'Are you sure you want to delete ${_user!.fullName}? This action cannot be undone.',
      confirmText: 'Delete',
      confirmColor: AppTheme.errorColor,
    );
    if (confirmed == true && _user?.id != null && mounted) {
      final success = await ref.read(usersProvider.notifier).deleteUser(_user!.id!);
      if (success && mounted) {
        Navigator.pop(context);
      } else if (mounted) {
        AppHelpers.showSnackBar(context, 'Failed to delete user', isError: true);
      }
    }
  }

  void _showChangeRoleDialog() {
    String? selectedRole = _user!.effectiveRole;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Change Role'),
          content: DropdownButtonFormField<String>(
            value: selectedRole,
            decoration: const InputDecoration(
              labelText: 'Role',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 'ROLE_ADMIN', child: Text('Admin')),
              DropdownMenuItem(value: 'ROLE_DEALER', child: Text('Dealer')),
              DropdownMenuItem(value: 'ROLE_CUSTOMER', child: Text('Customer')),
            ],
            onChanged: (v) => setDialogState(() => selectedRole = v),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (selectedRole != null) {
                  Navigator.pop(ctx);
                  final success = await ref
                      .read(usersProvider.notifier)
                      .updateUserRole(_user!.id!, selectedRole!);
                  if (mounted) {
                    if (success) {
                      AppHelpers.showSnackBar(context, 'Role updated');
                      _loadUser();
                    } else {
                      AppHelpers.showSnackBar(context, 'Failed to update role', isError: true);
                    }
                  }
                }
              },
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditSheet() {
    final u = _user!;
    final formKey = GlobalKey<FormState>();
    final displayNameCtrl = TextEditingController(text: u.displayName);
    final emailCtrl = TextEditingController(text: u.email);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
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
                        'Edit User',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: displayNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Display Name *',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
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
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () async {
                      if (formKey.currentState?.validate() ?? false) {
                        final data = {
                          'display_name': displayNameCtrl.text.trim(),
                          'email': emailCtrl.text.trim(),
                        };
                        Navigator.pop(ctx);
                        final success = await ref
                            .read(usersProvider.notifier)
                            .updateUser(u.id!, data);
                        if (mounted) {
                          if (success) {
                            AppHelpers.showSnackBar(context, 'User updated successfully');
                            _loadUser();
                          } else {
                            AppHelpers.showSnackBar(context, 'Failed to update user',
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

  String _initials(UserModel user) {
    final name = user.fullName.trim();
    if (name.isEmpty) return '?';
    final parts = name.split(RegExp(r'\s+'));
    final first = parts.isNotEmpty ? parts.first[0] : '';
    final last = parts.length > 1 ? parts.last[0] : '';
    if (first.isEmpty) return '?';
    return '$first$last'.toUpperCase();
  }

  static Color _roleColor(String role) {
    final r = role.toUpperCase();
    if (r.contains('ADMIN')) return AppTheme.errorColor;
    if (r.contains('DEALER')) return AppTheme.infoColor;
    return AppTheme.successColor;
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
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

