import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/loan_service.dart';
import '../../data/models/loan_model.dart';

class LoansState {
  final bool isLoading;
  final List<LoanModel> loans;
  final String? errorMessage;
  final String? filter; // 'all', 'active', 'default'

  const LoansState({
    this.isLoading = false,
    this.loans = const [],
    this.errorMessage,
    this.filter,
  });

  LoansState copyWith({
    bool? isLoading,
    List<LoanModel>? loans,
    String? errorMessage,
    String? filter,
  }) {
    return LoansState(
      isLoading: isLoading ?? this.isLoading,
      loans: loans ?? this.loans,
      errorMessage: errorMessage,
      filter: filter ?? this.filter,
    );
  }

  List<LoanModel> get filteredLoans {
    if (filter == 'default') {
      return loans.where((l) => l.isInDefault).toList();
    }
    if (filter == 'active') {
      return loans.where((l) => l.status == 'ACTIVE').toList();
    }
    return loans;
  }

  int get activeCount => loans.where((l) => l.status == 'ACTIVE').length;
  int get defaultCount => loans.where((l) => l.isInDefault).length;
}

class LoansNotifier extends StateNotifier<LoansState> {
  final LoanService _service;

  LoansNotifier(this._service) : super(const LoansState());

  Future<void> loadLoans({String? filter}) async {
    state = state.copyWith(isLoading: true, errorMessage: null, filter: filter);
    try {
      final response = await _service.getLoans();
      List<LoanModel> loans = [];
      if (response['data'] != null) {
        final data = response['data'];
        if (data is Map && data['content'] != null) {
          loans = (data['content'] as List)
              .map((e) => LoanModel.fromJson(e as Map<String, dynamic>))
              .toList();
        } else if (data is List) {
          loans = data
              .map((e) => LoanModel.fromJson(e as Map<String, dynamic>))
              .toList();
          print(data);
        }
      }
      state = state.copyWith(isLoading: false, loans: loans);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void setFilter(String? filter) {
    state = state.copyWith(filter: filter);
  }

  Future<void> refresh() => loadLoans(filter: state.filter);
}

final loansProvider = StateNotifierProvider<LoansNotifier, LoansState>((ref) {
  return LoansNotifier(ref.watch(loanServiceProvider));
});

// Loan Detail with Payments
class LoanDetailState {
  final bool isLoading;
  final LoanModel? loan;
  final List<PaymentModel> payments;
  final String? errorMessage;

  const LoanDetailState({
    this.isLoading = false,
    this.loan,
    this.payments = const [],
    this.errorMessage,
  });

  LoanDetailState copyWith({
    bool? isLoading,
    LoanModel? loan,
    List<PaymentModel>? payments,
    String? errorMessage,
  }) {
    return LoanDetailState(
      isLoading: isLoading ?? this.isLoading,
      loan: loan ?? this.loan,
      payments: payments ?? this.payments,
      errorMessage: errorMessage,
    );
  }
}

class LoanDetailNotifier extends StateNotifier<LoanDetailState> {
  final LoanService _service;

  LoanDetailNotifier(this._service) : super(const LoanDetailState());

  Future<void> loadLoanDetail(String loanId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final detailResponse = await _service.getLoanDetail(loanId);
      LoanModel? loan;
      if (detailResponse['data'] != null) {
        final data = detailResponse['data'];
        if (data is List && data.isNotEmpty) {
          loan = LoanModel.fromJson(data.first as Map<String, dynamic>);
        } else if (data is Map<String, dynamic>) {
          loan = LoanModel.fromJson(data);
        }
      }

      List<PaymentModel> payments = [];
      try {
        final paymentsResponse = await _service.getLoanPayments(loanId);
        if (paymentsResponse['data'] != null) {
          final data = paymentsResponse['data'];
          if (data is List) {
            payments = data
                .map((e) => PaymentModel.fromJson(e as Map<String, dynamic>))
                .toList();
          }
        }
      } catch (_) {}

      // Use embedded payments from loan if separate endpoint returned nothing
      if (payments.isEmpty && loan?.payments != null && loan!.payments!.isNotEmpty) {
        payments = loan.payments!;
      }

      state = state.copyWith(
        isLoading: false,
        loan: loan,
        payments: payments,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }
}

final loanDetailProvider = StateNotifierProvider.family<
    LoanDetailNotifier, LoanDetailState, String>((ref, loanId) {
  final notifier = LoanDetailNotifier(ref.watch(loanServiceProvider));
  notifier.loadLoanDetail(loanId);
  return notifier;
});
