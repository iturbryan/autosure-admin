import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../data/models/vehicle_model.dart';
import '../providers/vehicles_provider.dart';

class VehiclesListScreen extends ConsumerStatefulWidget {
  const VehiclesListScreen({super.key});

  @override
  ConsumerState<VehiclesListScreen> createState() => _VehiclesListScreenState();
}

class _VehiclesListScreenState extends ConsumerState<VehiclesListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    Future.microtask(() {
      ref.read(vehiclesProvider.notifier).loadVehicles(refresh: true);
      ref.read(vehiclesProvider.notifier).loadAvailableVehicles();
      ref.read(vehiclesProvider.notifier).loadMakes();
      ref.read(vehiclesProvider.notifier).loadStockSheets();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(vehiclesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vehicles'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(vehiclesProvider.notifier).refresh(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.secondaryColor,
          indicatorWeight: 3,
          tabs: const [
            Tab(text: 'All Vehicles'),
            Tab(text: 'Available'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddVehicleSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Vehicle'),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildVehiclesList(state.vehicles, state.isLoading, state.errorMessage),
          _buildVehiclesList(state.availableVehicles, state.isLoading, state.errorMessage),
        ],
      ),
    );
  }

  Widget _buildVehiclesList(List<VehicleModel> vehicles, bool isLoading, String? error) {
    if (isLoading && vehicles.isEmpty) {
      return const LoadingWidget(message: 'Loading vehicles...');
    }
    if (error != null && vehicles.isEmpty) {
      return ErrorRetryWidget(
        message: error,
        onRetry: () => ref.read(vehiclesProvider.notifier).refresh(),
      );
    }
    if (vehicles.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.directions_car_outlined,
        title: 'No vehicles found',
        subtitle: 'Add vehicles to your inventory',
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(vehiclesProvider.notifier).refresh(),
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: vehicles.length,
        itemBuilder: (context, index) => _VehicleCard(vehicle: vehicles[index]),
      ),
    );
  }

  void _showAddVehicleSheet(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final regController = TextEditingController();
    final vinController = TextEditingController();
    final yearController = TextEditingController();
    final mileageController = TextEditingController();
    final priceController = TextEditingController();
    final trackerController = TextEditingController();
    String? selectedMakeId;
    String? selectedModelId;
    String? selectedCondition;
    String? selectedColor;
    String? selectedStockSheetId;
    List<VehicleModelRef> modelOptions = [];
    bool modelsLoading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final state = ref.watch(vehiclesProvider);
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
                            'Add New Vehicle',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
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
                        controller: regController,
                        decoration: const InputDecoration(
                          labelText: 'Registration Number *',
                          hintText: 'e.g. KDA 456B',
                          prefixIcon: Icon(Icons.confirmation_number),
                        ),
                        validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: vinController,
                        decoration: const InputDecoration(
                          labelText: 'VIN Number *',
                          hintText: 'Vehicle Identification Number',
                          prefixIcon: Icon(Icons.qr_code),
                        ),
                        validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: selectedMakeId,
                        decoration: const InputDecoration(
                          labelText: 'Make *',
                          prefixIcon: Icon(Icons.directions_car),
                        ),
                        items: state.makes
                            .map((m) => DropdownMenuItem(
                                  value: m.id,
                                  child: Text(m.name),
                                ))
                            .toList(),
                        onChanged: (v) async {
                          setModalState(() {
                            selectedMakeId = v;
                            selectedModelId = null;
                            modelOptions = [];
                            modelsLoading = true;
                          });
                          final models = await ref
                              .read(vehiclesProvider.notifier)
                              .loadModelsForMake(v!);
                          setModalState(() {
                            modelOptions = models;
                            modelsLoading = false;
                          });
                        },
                        validator: (v) => v == null ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        key: ValueKey(selectedMakeId),
                        value: selectedModelId,
                        decoration: InputDecoration(
                          labelText: 'Model *',
                          prefixIcon: modelsLoading
                              ? const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                )
                              : const Icon(Icons.directions_car_filled),
                        ),
                        items: modelOptions
                            .map((m) => DropdownMenuItem(
                                  value: m.id,
                                  child: Text(m.name),
                                ))
                            .toList(),
                        onChanged: modelsLoading
                            ? null
                            : (v) => setModalState(() => selectedModelId = v),
                        validator: (v) => v == null ? 'Required' : null,
                        disabledHint: selectedMakeId == null
                            ? const Text('Select a make first')
                            : const Text('Loading models...'),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: yearController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Year *',
                                hintText: '2024',
                                prefixIcon: Icon(Icons.calendar_today),
                              ),
                              validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: mileageController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Mileage (km)',
                                hintText: '15000',
                                prefixIcon: Icon(Icons.speed),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: selectedCondition,
                        decoration: const InputDecoration(
                          labelText: 'Condition *',
                          prefixIcon: Icon(Icons.star_outline),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'NEW', child: Text('New')),
                          DropdownMenuItem(value: 'FOREIGN_USED', child: Text('Foreign Used')),
                          DropdownMenuItem(value: 'LOCAL_USED', child: Text('Local Used')),
                        ],
                        onChanged: (v) => setModalState(() => selectedCondition = v),
                        validator: (v) => v == null ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: selectedColor,
                        decoration: const InputDecoration(
                          labelText: 'Color',
                          prefixIcon: Icon(Icons.palette),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'WHITE', child: Text('White')),
                          DropdownMenuItem(value: 'BLACK', child: Text('Black')),
                          DropdownMenuItem(value: 'SILVER', child: Text('Silver')),
                          DropdownMenuItem(value: 'RED', child: Text('Red')),
                          DropdownMenuItem(value: 'BLUE', child: Text('Blue')),
                          DropdownMenuItem(value: 'GREY', child: Text('Grey')),
                        ],
                        onChanged: (v) => setModalState(() => selectedColor = v),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: priceController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Market Value (KES) *',
                          hintText: '3500000',
                          prefixIcon: Icon(Icons.monetization_on),
                        ),
                        validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: selectedStockSheetId,
                        decoration: const InputDecoration(
                          labelText: 'Stock Sheet',
                          prefixIcon: Icon(Icons.inventory_2_outlined),
                        ),
                        items: [
                          for (final s in state.stockSheets)
                            DropdownMenuItem<String>(
                              value: s.id,
                              child: Text(s.name),
                            ),
                        ],
                        onChanged: (v) => setModalState(() => selectedStockSheetId = v),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: trackerController,
                        decoration: const InputDecoration(
                          labelText: 'GPS Tracker ID',
                          hintText: 'GPS-TRK-001',
                          prefixIcon: Icon(Icons.gps_fixed),
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () async {
                          if (formKey.currentState?.validate() ?? false) {
                            final data = {
                              'registration_number': regController.text.trim(),
                              'vin_number': vinController.text.trim(),
                              'make_id': selectedMakeId,
                              'model_id': selectedModelId,
                              'year': int.tryParse(yearController.text) ?? 2024,
                              'mileage': int.tryParse(mileageController.text) ?? 0,
                              'condition': selectedCondition,
                              'color': selectedColor,
                              'market_value': double.tryParse(priceController.text) ?? 0,
                              'stock_sheet_id': selectedStockSheetId,
                              'gps_tracker_id': trackerController.text.trim().isEmpty
                                  ? null
                                  : trackerController.text.trim(),
                            };
                            Navigator.pop(ctx);
                            final success = await ref
                                .read(vehiclesProvider.notifier)
                                .addVehicle(data);
                            if (success && context.mounted) {
                              AppHelpers.showSnackBar(context, 'Vehicle added successfully');
                            } else if (context.mounted) {
                              AppHelpers.showSnackBar(context, 'Failed to add vehicle',
                                  isError: true);
                            }
                          }
                        },
                        child: const Text('Add Vehicle'),
                      ),
                      const SizedBox(height: 16),
                    ],       // Column children
                  ),         // Column
                ),           // Form
              ),             // SingleChildScrollView
            );               // Padding - returned from StatefulBuilder builder
          },                 // StatefulBuilder builder callback
        );                   // StatefulBuilder constructor
      },                     // showModalBottomSheet builder callback
    );                       // showModalBottomSheet call
  }
}

class _VehicleCard extends StatelessWidget {
  final VehicleModel vehicle;

  const _VehicleCard({required this.vehicle});

  @override
  Widget build(BuildContext context) {
    final isAvailable = vehicle.isAvailable;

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
        onTap: () => context.push('/vehicles/${vehicle.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: (isAvailable ? AppTheme.successColor : AppTheme.textSecondary)
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.directions_car,
                      color: isAvailable ? AppTheme.successColor : AppTheme.textSecondary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          vehicle.displayName.isNotEmpty ? vehicle.displayName : 'Unknown Vehicle',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          vehicle.registrationNumber ?? 'No Reg.',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(status: isAvailable ? 'AVAILABLE' : 'ASSIGNED'),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  _InfoChip(icon: Icons.palette, label: vehicle.color ?? 'N/A'),
                  const SizedBox(width: 12),
                  _InfoChip(
                    icon: Icons.speed,
                    label: vehicle.mileage != null ? '${Formatters.number(vehicle.mileage!)} km' : 'N/A',
                  ),
                  const SizedBox(width: 12),
                  _InfoChip(
                    icon: Icons.star_outline,
                    label: vehicle.condition?.replaceAll('_', ' ') ?? 'N/A',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (vehicle.marketValue != null) ...[
                    Text(
                      Formatters.currency(vehicle.marketValue!),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                  if (vehicle.stockSheet?.name != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _InfoChip(
                          icon: Icons.inventory_2_outlined,
                          label: vehicle.stockSheet!.name,
                        ),
                      ],
                    ),
                  ],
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
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        ),
      ],
    );
  }
}
