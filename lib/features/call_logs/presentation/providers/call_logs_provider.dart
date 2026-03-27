import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/call_log_service.dart';
import '../../data/models/call_log_model.dart';

class CallLogsState {
  final bool isLoading;
  final List<CallLogModel> callLogs;
  final String? errorMessage;
  final int currentPage;
  final bool hasMore;

  const CallLogsState({
    this.isLoading = false,
    this.callLogs = const [],
    this.errorMessage,
    this.currentPage = 0,
    this.hasMore = true,
  });

  CallLogsState copyWith({
    bool? isLoading,
    List<CallLogModel>? callLogs,
    String? errorMessage,
    int? currentPage,
    bool? hasMore,
  }) {
    return CallLogsState(
      isLoading: isLoading ?? this.isLoading,
      callLogs: callLogs ?? this.callLogs,
      errorMessage: errorMessage,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

class CallLogsNotifier extends StateNotifier<CallLogsState> {
  final CallLogService _service;

  CallLogsNotifier(this._service) : super(const CallLogsState());

  Future<void> loadCallLogs({bool refresh = false, String? loanId, String? customerId}) async {
    if (state.isLoading) return;
    final page = refresh ? 0 : state.currentPage;
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final dynamic response;
      if (loanId != null) {
        response = await _service.getCallLogsByLoan(loanId, page: page);
      } else if (customerId != null) {
        response = await _service.getCallLogsByCustomer(customerId, page: page);
      } else {
        response = await _service.getCallLogs(page: page);
      }

      List<CallLogModel> logs = [];
      if (response is List) {
        logs = response
            .map((e) => CallLogModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response is Map) {
        final data = response['data'];
        if (data is Map && data['content'] != null) {
          logs = (data['content'] as List)
              .map((e) => CallLogModel.fromJson(e as Map<String, dynamic>))
              .toList();
        } else if (data is List) {
          logs = data
              .map((e) => CallLogModel.fromJson(e as Map<String, dynamic>))
              .toList();
        } else if (response['content'] != null && response['content'] is List) {
          logs = (response['content'] as List)
              .map((e) => CallLogModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }

      state = state.copyWith(
        isLoading: false,
        callLogs: refresh ? logs : [...state.callLogs, ...logs],
        currentPage: page + 1,
        hasMore: logs.length >= 20,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<bool> submitCallLog(Map<String, dynamic> data) async {
    try {
      await _service.createCallLog(data);
      await loadCallLogs(refresh: true);
      return true;
    } catch (e) {
      debugPrint('Failed to submit call log: $e');
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<void> refresh({String? customerId}) =>
      loadCallLogs(refresh: true, customerId: customerId);
}

final callLogsProvider =
    StateNotifierProvider<CallLogsNotifier, CallLogsState>((ref) {
  return CallLogsNotifier(ref.watch(callLogServiceProvider));
});

/// Provider for loading call logs scoped to a specific customer
final customerCallLogsProvider = StateNotifierProvider.family<
    CallLogsNotifier, CallLogsState, String>((ref, customerId) {
  final notifier = CallLogsNotifier(ref.watch(callLogServiceProvider));
  notifier.loadCallLogs(customerId: customerId);
  return notifier;
});
