import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/payment_service.dart';
import '../../../loans/data/models/loan_model.dart';

class PaymentsState {
  final bool isLoading;
  final List<PaymentModel> allPayments;
  final String? errorMessage;
  final String? filter; // 'all', 'paid', 'late', 'missed'

  const PaymentsState({
    this.isLoading = false,
    this.allPayments = const [],
    this.errorMessage,
    this.filter,
  });

  PaymentsState copyWith({
    bool? isLoading,
    List<PaymentModel>? allPayments,
    String? errorMessage,
    String? filter,
  }) {
    return PaymentsState(
      isLoading: isLoading ?? this.isLoading,
      allPayments: allPayments ?? this.allPayments,
      errorMessage: errorMessage,
      filter: filter ?? this.filter,
    );
  }

  List<PaymentModel> get filteredPayments {
    if (filter == 'paid') {
      return allPayments.where((p) => p.status?.toUpperCase() == 'PAID').toList();
    }
    if (filter == 'late') {
      return allPayments.where((p) => p.isLate == true).toList();
    }
    if (filter == 'missed') {
      return allPayments.where((p) =>
          p.status?.toUpperCase() == 'MISSED' || p.status?.toUpperCase() == 'OVERDUE').toList();
    }
    return allPayments;
  }

  int get paidCount => allPayments.where((p) => p.status?.toUpperCase() == 'PAID').length;
  int get lateCount => allPayments.where((p) => p.isLate == true).length;
  int get missedCount => allPayments.where((p) =>
      p.status?.toUpperCase() == 'MISSED' || p.status?.toUpperCase() == 'OVERDUE').length;
}

class PaymentsNotifier extends StateNotifier<PaymentsState> {
  final PaymentService _service;

  PaymentsNotifier(this._service) : super(const PaymentsState());

  Future<void> loadPaymentsForLoan(String loanId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final response = await _service.getLoanPayments(loanId);
      List<PaymentModel> payments = [];
      if (response['data'] != null) {
        final data = response['data'];
        if (data is List) {
          payments = data
              .map((e) => PaymentModel.fromJson(e as Map<String, dynamic>))
              .toList();
        } else if (data is Map && data['content'] != null) {
          payments = (data['content'] as List)
              .map((e) => PaymentModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }
      state = state.copyWith(isLoading: false, allPayments: payments);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void setFilter(String? filter) {
    state = state.copyWith(filter: filter);
  }

  Future<void> refresh(String loanId) => loadPaymentsForLoan(loanId);
}

final paymentsProvider =
    StateNotifierProvider.family<PaymentsNotifier, PaymentsState, String>((ref, loanId) {
  final notifier = PaymentsNotifier(ref.watch(paymentServiceProvider));
  notifier.loadPaymentsForLoan(loanId);
  return notifier;
});

