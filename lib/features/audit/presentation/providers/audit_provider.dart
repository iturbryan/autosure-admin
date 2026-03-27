import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/audit_service.dart';
import '../../data/models/audit_log_model.dart';

class AuditState {
  final bool isLoading;
  final List<AuditLogModel> logs;
  final String? errorMessage;
  final String? eventTypeFilter;
  final int currentPage;
  final bool hasMore;

  const AuditState({
    this.isLoading = false,
    this.logs = const [],
    this.errorMessage,
    this.eventTypeFilter,
    this.currentPage = 0,
    this.hasMore = true,
  });

  AuditState copyWith({
    bool? isLoading,
    List<AuditLogModel>? logs,
    String? errorMessage,
    String? eventTypeFilter,
    int? currentPage,
    bool? hasMore,
  }) {
    return AuditState(
      isLoading: isLoading ?? this.isLoading,
      logs: logs ?? this.logs,
      errorMessage: errorMessage,
      eventTypeFilter: eventTypeFilter ?? this.eventTypeFilter,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

class AuditNotifier extends StateNotifier<AuditState> {
  final AuditService _service;

  AuditNotifier(this._service) : super(const AuditState());

  Future<void> loadAuditLogs({String? eventType, bool refresh = false}) async {
    if (state.isLoading) return;
    final page = refresh ? 0 : state.currentPage;
    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
      eventTypeFilter: eventType ?? state.eventTypeFilter,
    );

    try {
      final response = await _service.getAuditLogs(
        page: page,
        size: 50,
        eventType: eventType ?? state.eventTypeFilter,
      );

      List<AuditLogModel> logs = [];
      if (response['data'] != null) {
        final data = response['data'];
        if (data is Map && data['content'] != null) {
          logs = (data['content'] as List)
              .map((e) => AuditLogModel.fromJson(e as Map<String, dynamic>))
              .toList();
        } else if (data is List) {
          logs = data
              .map((e) => AuditLogModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }

      state = state.copyWith(
        isLoading: false,
        logs: refresh ? logs : [...state.logs, ...logs],
        currentPage: page + 1,
        hasMore: logs.length >= 50,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void setFilter(String? eventType) {
    loadAuditLogs(eventType: eventType, refresh: true);
  }

  Future<void> refresh() => loadAuditLogs(refresh: true);
}

final auditProvider = StateNotifierProvider<AuditNotifier, AuditState>((ref) {
  return AuditNotifier(ref.watch(auditServiceProvider));
});

