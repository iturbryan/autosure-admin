import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/dashboard_service.dart';
import '../../data/models/dashboard_stats.dart';
import '../../../applications/data/models/application_model.dart';

class DashboardState {
  final bool isLoading;
  final DashboardStats stats;
  final List<ApplicationModel> recentApplications;
  final String? errorMessage;

  DashboardState({
    this.isLoading = false,
    DashboardStats? stats,
    this.recentApplications = const [],
    this.errorMessage,
  }) : stats = stats ?? DashboardStats.empty();

  DashboardState copyWith({
    bool? isLoading,
    DashboardStats? stats,
    List<ApplicationModel>? recentApplications,
    String? errorMessage,
  }) {
    return DashboardState(
      isLoading: isLoading ?? this.isLoading,
      stats: stats ?? this.stats,
      recentApplications: recentApplications ?? this.recentApplications,
      errorMessage: errorMessage,
    );
  }
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  final DashboardService _service;

  DashboardNotifier(this._service) : super(DashboardState());

  Future<void> loadDashboard() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final statsResponse = await _service.getDashboardStats();
      DashboardStats stats = DashboardStats.empty();
      if (statsResponse['data'] != null) {
        stats = DashboardStats.fromJson(
            statsResponse['data'] as Map<String, dynamic>);
      }

      List<ApplicationModel> recentApps = [];
      try {
        final recentResponse = await _service.getRecentApplications();
        if (recentResponse['data'] != null) {
          final data = recentResponse['data'];
          List rawList = [];
          if (data is Map && data['content'] != null) {
            rawList = data['content'] as List;
          } else if (data is List) {
            rawList = data;
          }
          recentApps = rawList
              .map((e) =>
                  ApplicationModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      } catch (_) {}

      state = state.copyWith(
        isLoading: false,
        stats: stats,
        recentApplications: recentApps,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }
}

final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  return DashboardNotifier(ref.watch(dashboardServiceProvider));
});

