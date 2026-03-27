import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../data/vehicle_service.dart';
import '../../data/models/vehicle_model.dart';
import '../providers/vehicles_provider.dart';

class VehicleDetailScreen extends ConsumerStatefulWidget {
  final String vehicleId;
  const VehicleDetailScreen({super.key, required this.vehicleId});

  @override
  ConsumerState<VehicleDetailScreen> createState() => _VehicleDetailScreenState();
}

class _VehicleDetailScreenState extends ConsumerState<VehicleDetailScreen> {
  VehicleModel? _vehicle;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadVehicle();
  }

  Future<void> _loadVehicle() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final service = ref.read(vehicleServiceProvider);
      final response = await service.getVehicleById(widget.vehicleId);
      if (response['data'] != null) {
        setState(() {
          _vehicle = VehicleModel.fromJson(response['data'] as Map<String, dynamic>);
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
          _error = 'Vehicle not found';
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
        title: Text(_vehicle?.displayName ?? 'Vehicle Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadVehicle,
          ),
          if (_vehicle != null)
            PopupMenuButton<String>(
              onSelected: (action) => _handleAction(action),
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit Vehicle')),
                const PopupMenuItem(value: 'assign', child: Text('Assign to Application')),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete Vehicle', style: TextStyle(color: AppTheme.errorColor)),
                ),
              ],
            ),
        ],
      ),
      body: _isLoading
          ? const LoadingWidget(message: 'Loading vehicle...')
          : _error != null
              ? ErrorRetryWidget(message: _error!, onRetry: _loadVehicle)
              : _vehicle == null
                  ? const EmptyStateWidget(icon: Icons.error, title: 'Vehicle not found')
                  : _buildContent(),
    );
  }

  Widget _buildContent() {
    final v = _vehicle!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Vehicle Hero Card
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
                const Icon(Icons.directions_car, size: 56, color: Colors.white),
                const SizedBox(height: 12),
                Text(
                  v.displayName.isNotEmpty ? v.displayName : 'Unknown Vehicle',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  v.registrationNumber ?? 'No Registration',
                  style: const TextStyle(fontSize: 18, color: Colors.white70, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 12),
                StatusBadge(status: v.isAvailable ? 'AVAILABLE' : 'ASSIGNED'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Vehicle Info
          _buildSection('Vehicle Information', Icons.info_outline, [
            InfoRow(label: 'Registration', value: v.registrationNumber ?? 'N/A'),
            InfoRow(label: 'VIN', value: v.vinNumber ?? 'N/A'),
            if (v.engineNumber != null)
              InfoRow(label: 'Engine No.', value: v.engineNumber!),
            InfoRow(label: 'Make', value: v.effectiveMakeName ?? 'N/A'),
            InfoRow(label: 'Model', value: v.effectiveModelName ?? 'N/A'),
            InfoRow(label: 'Year', value: '${v.year ?? "N/A"}'),
            InfoRow(label: 'Color', value: v.color ?? 'N/A'),
            InfoRow(label: 'Condition', value: v.condition?.replaceAll('_', ' ') ?? 'N/A'),
            InfoRow(label: 'Body Type', value: v.effectiveBodyType ?? 'N/A'),
            InfoRow(label: 'Fuel Type', value: v.effectiveFuelType ?? 'N/A'),
            if (v.effectiveEngineSizeCc != null)
              InfoRow(label: 'Engine Size', value: '${v.effectiveEngineSizeCc} cc'),
            if (v.effectiveTurbo != null)
              InfoRow(label: 'Turbo', value: v.effectiveTurbo! ? 'Yes' : 'No'),
            if (v.effectiveMakeCountry != null)
              InfoRow(label: 'Origin', value: v.effectiveMakeCountry!),
            if (v.mileage != null)
              InfoRow(label: 'Mileage', value: '${Formatters.number(v.mileage!)} km'),
          ]),
          const SizedBox(height: 12),

          // Financial Info
          _buildSection('Financial', Icons.monetization_on_outlined, [
            InfoRow(
              label: 'Market Value',
              value: v.marketValue != null ? Formatters.currency(v.marketValue!) : 'N/A',
              valueColor: AppTheme.primaryColor,
            ),
            if (v.stockSheet?.name != null)
              InfoRow(label: 'Stock Sheet', value: v.stockSheet!.name),
          ]),
          const SizedBox(height: 12),

          // Tracking Info
          _buildSection('Tracking & Assignment', Icons.gps_fixed, [
            InfoRow(label: 'GPS Tracker', value: v.gpsTrackerId ?? 'Not installed'),
            InfoRow(label: 'Dealer', value: v.dealerName ?? 'N/A'),
            InfoRow(label: 'Assigned To', value: v.assignedTo ?? 'Not assigned'),
          ]),
          const SizedBox(height: 24),

          // Assign Button
          if (v.isAvailable)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showAssignDialog(),
                icon: const Icon(Icons.assignment_ind),
                label: const Text('Assign to Application'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          const SizedBox(height: 16),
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

  void _showAssignDialog() {
    final appIdController = TextEditingController();
    final customerIdController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Assign Vehicle'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: appIdController,
              decoration: InputDecoration(
                labelText: 'Application ID *',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: customerIdController,
              decoration: InputDecoration(
                labelText: 'Customer ID *',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (appIdController.text.isEmpty || customerIdController.text.isEmpty) return;
              Navigator.pop(ctx);
              final success = await ref.read(vehiclesProvider.notifier).assignVehicle({
                'application_id': appIdController.text.trim(),
                'customer_id': customerIdController.text.trim(),
                'registration_number': _vehicle?.registrationNumber,
                'vin_number': _vehicle?.vinNumber,
                'gps_tracker_id': _vehicle?.gpsTrackerId,
              });
              if (success && mounted) {
                AppHelpers.showSnackBar(context, 'Vehicle assigned successfully');
                _loadVehicle();
              }
            },
            child: const Text('Assign'),
          ),
        ],
      ),
    );
  }

  void _handleAction(String action) {
    switch (action) {
      case 'assign':
        _showAssignDialog();
        break;
      case 'delete':
        AppHelpers.showConfirmDialog(
          context,
          title: 'Delete Vehicle',
          message: 'Are you sure you want to delete this vehicle?',
          confirmText: 'Delete',
          confirmColor: AppTheme.errorColor,
        ).then((confirmed) async {
          if (confirmed == true && _vehicle?.id != null) {
            final success = await ref.read(vehiclesProvider.notifier).deleteVehicle(_vehicle!.id!);
            if (success && mounted) {
              Navigator.pop(context);
            }
          }
        });
        break;
      case 'edit':
        AppHelpers.showSnackBar(context, 'Edit functionality coming soon');
        break;
    }
  }
}
