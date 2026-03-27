import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/application_service.dart';
import '../../data/models/application_model.dart';

// Applications list state
class ApplicationsState {
  final bool isLoading;
  final List<ApplicationModel> applications;
  final String? errorMessage;
  final int currentPage;
  final int totalPages;
  final String? statusFilter;
  final bool hasMore;

  const ApplicationsState({
    this.isLoading = false,
    this.applications = const [],
    this.errorMessage,
    this.currentPage = 0,
    this.totalPages = 0,
    this.statusFilter,
    this.hasMore = true,
  });

  ApplicationsState copyWith({
    bool? isLoading,
    List<ApplicationModel>? applications,
    String? errorMessage,
    int? currentPage,
    int? totalPages,
    String? statusFilter,
    bool? hasMore,
  }) {
    return ApplicationsState(
      isLoading: isLoading ?? this.isLoading,
      applications: applications ?? this.applications,
      errorMessage: errorMessage,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      statusFilter: statusFilter ?? this.statusFilter,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

class ApplicationsNotifier extends StateNotifier<ApplicationsState> {
  final ApplicationService _service;

  ApplicationsNotifier(this._service) : super(const ApplicationsState());

  Future<void> loadApplications({String? status, bool refresh = false}) async {
    if (state.isLoading) return;

    final page = refresh ? 0 : state.currentPage;
    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
      statusFilter: status ?? state.statusFilter,
    );

    try {
      final response = await _service.getApplications(
        page: page,
        size: 20,
        status: status ?? state.statusFilter,
      );

      List<ApplicationModel> apps = [];
      int totalPages = 0;

      if (response['data'] != null) {
        final data = response['data'];
        if (data is Map) {
          final content = data['content'] as List? ?? [];
          apps = content
              .map((e) => ApplicationModel.fromJson(e as Map<String, dynamic>))
              .toList();
          totalPages = data['total_pages'] ?? data['totalPages'] ?? 0;
        } else if (data is List) {
          apps = data
              .map((e) => ApplicationModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }

      state = state.copyWith(
        isLoading: false,
        applications: refresh ? apps : [...state.applications, ...apps],
        currentPage: page + 1,
        totalPages: totalPages,
        hasMore: apps.length >= 20,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> refresh() async {
    await loadApplications(refresh: true);
  }

  void setFilter(String? status) {
    loadApplications(status: status, refresh: true);
  }
}

final applicationsProvider =
    StateNotifierProvider<ApplicationsNotifier, ApplicationsState>((ref) {
  return ApplicationsNotifier(ref.watch(applicationServiceProvider));
});

// Single application detail
class ApplicationDetailState {
  final bool isLoading;
  final ApplicationModel? application;
  final Map<String, dynamic>? riskAssessment;
  final Map<String, dynamic>? fraudChecks;
  final String? errorMessage;

  const ApplicationDetailState({
    this.isLoading = false,
    this.application,
    this.riskAssessment,
    this.fraudChecks,
    this.errorMessage,
  });

  ApplicationDetailState copyWith({
    bool? isLoading,
    ApplicationModel? application,
    Map<String, dynamic>? riskAssessment,
    Map<String, dynamic>? fraudChecks,
    String? errorMessage,
  }) {
    return ApplicationDetailState(
      isLoading: isLoading ?? this.isLoading,
      application: application ?? this.application,
      riskAssessment: riskAssessment ?? this.riskAssessment,
      fraudChecks: fraudChecks ?? this.fraudChecks,
      errorMessage: errorMessage,
    );
  }
}

class ApplicationDetailNotifier extends StateNotifier<ApplicationDetailState> {
  final ApplicationService _service;

  ApplicationDetailNotifier(this._service)
      : super(const ApplicationDetailState());

  Future<void> loadApplication(String id) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final response = await _service.getApplicationById(id);
      ApplicationModel? app;
      if (response['data'] != null) {
        app = ApplicationModel.fromJson(response['data'] as Map<String, dynamic>);
      }

      // Load risk and fraud data concurrently
      Map<String, dynamic>? riskData;
      Map<String, dynamic>? fraudData;
      try {
        final riskResponse = await _service.getRiskAssessment(id);
        riskData = riskResponse['data'] as Map<String, dynamic>?;
      } catch (_) {}
      try {
        final fraudResponse = await _service.getFraudChecks(id);
        fraudData = fraudResponse['data'] as Map<String, dynamic>?;
      } catch (_) {}

      state = state.copyWith(
        isLoading: false,
        application: app,
        riskAssessment: riskData,
        fraudChecks: fraudData,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  Future<bool> makeDecision({
    required String applicationId,
    required String decision,
    required String reason,
  }) async {
    try {
      await _service.makeDecision(
        applicationId: applicationId,
        decision: decision,
        reason: reason,
      );
      await loadApplication(applicationId);
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }
}

final applicationDetailProvider = StateNotifierProvider.family<
    ApplicationDetailNotifier, ApplicationDetailState, String>((ref, id) {
  final notifier = ApplicationDetailNotifier(ref.watch(applicationServiceProvider));
  notifier.loadApplication(id);
  return notifier;
});

