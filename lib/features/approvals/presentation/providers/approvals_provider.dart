import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../applications/data/models/application_model.dart';
import '../../data/approval_service.dart';

class ApprovalsState {
  final bool isLoading;
  final List<ApplicationModel> pendingApprovals;
  final List<ApplicationModel> approvalHistory;
  final String? errorMessage;

  const ApprovalsState({
    this.isLoading = false,
    this.pendingApprovals = const [],
    this.approvalHistory = const [],
    this.errorMessage,
  });

  ApprovalsState copyWith({
    bool? isLoading,
    List<ApplicationModel>? pendingApprovals,
    List<ApplicationModel>? approvalHistory,
    String? errorMessage,
  }) {
    return ApprovalsState(
      isLoading: isLoading ?? this.isLoading,
      pendingApprovals: pendingApprovals ?? this.pendingApprovals,
      approvalHistory: approvalHistory ?? this.approvalHistory,
      errorMessage: errorMessage,
    );
  }
}

class ApprovalsNotifier extends StateNotifier<ApprovalsState> {
  final ApprovalService _service;

  ApprovalsNotifier(this._service) : super(const ApprovalsState());

  Future<void> loadPendingApprovals() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final response = await _service.getPendingApprovals();
      List<ApplicationModel> apps = [];
      if (response['data'] != null) {
        final data = response['data'];
        if (data is Map && data['content'] != null) {
          apps = (data['content'] as List)
              .map((e) => ApplicationModel.fromJson(e as Map<String, dynamic>))
              .toList();
        } else if (data is List) {
          apps = data
              .map((e) => ApplicationModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }
      state = state.copyWith(isLoading: false, pendingApprovals: apps);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> loadApprovalHistory() async {
    try {
      final response = await _service.getApprovalHistory();
      List<ApplicationModel> apps = [];
      if (response['data'] != null) {
        final data = response['data'];
        if (data is Map && data['content'] != null) {
          apps = (data['content'] as List)
              .map((e) => ApplicationModel.fromJson(e as Map<String, dynamic>))
              .where((a) => a.status == 'APPROVED' || a.status == 'REJECTED')
              .toList();
        } else if (data is List) {
          apps = data
              .map((e) => ApplicationModel.fromJson(e as Map<String, dynamic>))
              .where((a) => a.status == 'APPROVED' || a.status == 'REJECTED')
              .toList();
        }
      }
      state = state.copyWith(approvalHistory: apps);
    } catch (_) {}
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
      await loadPendingApprovals();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<void> refresh() async {
    await Future.wait([
      loadPendingApprovals(),
      loadApprovalHistory(),
    ]);
  }
}

final approvalsProvider =
    StateNotifierProvider<ApprovalsNotifier, ApprovalsState>((ref) {
  return ApprovalsNotifier(ref.watch(approvalServiceProvider));
});

