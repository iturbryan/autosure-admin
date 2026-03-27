import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/vehicle_service.dart';
import '../../data/models/vehicle_model.dart';

class VehiclesState {
  final bool isLoading;
  final List<VehicleModel> vehicles;
  final List<VehicleModel> availableVehicles;
  final List<VehicleMake> makes;
  final List<VehicleStockSheet> stockSheets;
  final String? errorMessage;
  final int currentPage;
  final bool hasMore;

  const VehiclesState({
    this.isLoading = false,
    this.vehicles = const [],
    this.availableVehicles = const [],
    this.makes = const [],
    this.stockSheets = const [],
    this.errorMessage,
    this.currentPage = 0,
    this.hasMore = true,
  });

  VehiclesState copyWith({
    bool? isLoading,
    List<VehicleModel>? vehicles,
    List<VehicleModel>? availableVehicles,
    List<VehicleMake>? makes,
    List<VehicleStockSheet>? stockSheets,
    String? errorMessage,
    int? currentPage,
    bool? hasMore,
  }) {
    return VehiclesState(
      isLoading: isLoading ?? this.isLoading,
      vehicles: vehicles ?? this.vehicles,
      availableVehicles: availableVehicles ?? this.availableVehicles,
      makes: makes ?? this.makes,
      stockSheets: stockSheets ?? this.stockSheets,
      errorMessage: errorMessage,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

class VehiclesNotifier extends StateNotifier<VehiclesState> {
  final VehicleService _service;

  VehiclesNotifier(this._service) : super(const VehiclesState());

  Future<void> loadVehicles({bool refresh = false}) async {
    if (state.isLoading) return;
    final page = refresh ? 0 : state.currentPage;
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final response = await _service.getVehicles(page: page);
      List<VehicleModel> vehicles = [];
      if (response['data'] != null) {
        final data = response['data'];
        if (data is Map && data['content'] != null) {
          vehicles = (data['content'] as List)
              .map((e) => VehicleModel.fromJson(e as Map<String, dynamic>))
              .toList();
        } else if (data is List) {
          vehicles = data
              .map((e) => VehicleModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }

      state = state.copyWith(
        isLoading: false,
        vehicles: refresh ? vehicles : [...state.vehicles, ...vehicles],
        currentPage: page + 1,
        hasMore: vehicles.length >= 20,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> loadAvailableVehicles() async {
    try {
      final response = await _service.getAvailableVehicles();
      List<VehicleModel> vehicles = [];
      if (response['data'] != null) {
        final data = response['data'];
        if (data is List) {
          vehicles = data
              .map((e) => VehicleModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }
      state = state.copyWith(availableVehicles: vehicles);
    } catch (_) {}
  }

  Future<void> loadMakes() async {
    try {
      final response = await _service.getMakes();
      if (response['data'] != null && response['data'] is List) {
        final makes = (response['data'] as List)
            .map((e) => VehicleMake.fromJson(e as Map<String, dynamic>))
            .toList();
        state = state.copyWith(makes: makes);
      }
    } catch (_) {}
  }
  Future<void> loadStockSheets() async {
    try {
      final response = await _service.getStockSheets();
      print(response);
      if (response['data'] != null && response['data'] is List) {
        final sheets = (response['data'] as List)
            .map((e) => VehicleStockSheet.fromJson(e as Map<String, dynamic>))
            .toList();
        state = state.copyWith(stockSheets: sheets);
      }
    } catch (_) {
      print("Error loading stock sheets: ");
    }
  }

  Future<List<VehicleModelRef>> loadModelsForMake(String makeId) async {
    try {
      final response = await _service.getModels(makeId);
      if (response['data'] != null && response['data'] is List) {

        return (response['data'] as List)
            .map((e) => VehicleModelRef.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<bool> addVehicle(Map<String, dynamic> data) async {
    try {
      await _service.addVehicle(data);
      await loadVehicles(refresh: true);
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> updateVehicle(String id, Map<String, dynamic> data) async {
    try {
      await _service.updateVehicle(id, data);
      await loadVehicles(refresh: true);
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> deleteVehicle(String id) async {
    try {
      await _service.deleteVehicle(id);
      await loadVehicles(refresh: true);
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> assignVehicle(Map<String, dynamic> data) async {
    try {
      await _service.assignVehicle(data);
      await loadVehicles(refresh: true);
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<void> refresh() => loadVehicles(refresh: true);
}

final vehiclesProvider =
    StateNotifierProvider<VehiclesNotifier, VehiclesState>((ref) {
  return VehiclesNotifier(ref.watch(vehicleServiceProvider));
});
