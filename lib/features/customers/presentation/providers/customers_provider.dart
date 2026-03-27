import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/customer_service.dart';
import '../../data/models/customer_model.dart';

class CustomersState {
  final bool isLoading;
  final List<CustomerModel> customers;
  final String? errorMessage;
  final int currentPage;
  final bool hasMore;
  final String? searchQuery;

  const CustomersState({
    this.isLoading = false,
    this.customers = const [],
    this.errorMessage,
    this.currentPage = 0,
    this.hasMore = true,
    this.searchQuery,
  });

  CustomersState copyWith({
    bool? isLoading,
    List<CustomerModel>? customers,
    String? errorMessage,
    int? currentPage,
    bool? hasMore,
    String? searchQuery,
  }) {
    return CustomersState(
      isLoading: isLoading ?? this.isLoading,
      customers: customers ?? this.customers,
      errorMessage: errorMessage,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  List<CustomerModel> get filteredCustomers {
    if (searchQuery == null || searchQuery!.isEmpty) return customers;
    final q = searchQuery!.toLowerCase();
    return customers.where((c) {
      return (c.fullName.toLowerCase().contains(q)) ||
          (c.email?.toLowerCase().contains(q) ?? false) ||
          (c.phoneNumber?.contains(q) ?? false) ||
          (c.nationalId?.contains(q) ?? false);
    }).toList();
  }
}

class CustomersNotifier extends StateNotifier<CustomersState> {
  final CustomerService _service;

  CustomersNotifier(this._service) : super(const CustomersState());

  Future<void> loadCustomers({bool refresh = false}) async {
    if (state.isLoading) return;
    final page = refresh ? 0 : state.currentPage;
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final response = await _service.getCustomers(page: page);
      List<CustomerModel> customers = [];

      if (response['data'] != null) {
        final data = response['data'];
        if (data is Map && data['content'] != null) {
          customers = (data['content'] as List)
              .map((e) => CustomerModel.fromJson(e as Map<String, dynamic>))
              .toList();
        } else if (data is List) {
          customers = data
              .map((e) => CustomerModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }

      state = state.copyWith(
        isLoading: false,
        customers: refresh ? customers : [...state.customers, ...customers],
        currentPage: page + 1,
        hasMore: customers.length >= 20,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void search(String query) {
    state = state.copyWith(searchQuery: query);
  }

  Future<void> refresh() => loadCustomers(refresh: true);
}

final customersProvider =
    StateNotifierProvider<CustomersNotifier, CustomersState>((ref) {
  return CustomersNotifier(ref.watch(customerServiceProvider));
});

// Single customer detail provider
class CustomerDetailState {
  final bool isLoading;
  final CustomerModel? customer;
  final String? errorMessage;

  const CustomerDetailState({
    this.isLoading = false,
    this.customer,
    this.errorMessage,
  });

  CustomerDetailState copyWith({
    bool? isLoading,
    CustomerModel? customer,
    String? errorMessage,
  }) {
    return CustomerDetailState(
      isLoading: isLoading ?? this.isLoading,
      customer: customer ?? this.customer,
      errorMessage: errorMessage,
    );
  }
}

class CustomerDetailNotifier extends StateNotifier<CustomerDetailState> {
  final CustomerService _service;

  CustomerDetailNotifier(this._service) : super(const CustomerDetailState());

  Future<void> loadCustomer(String customerId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final response = await _service.getCustomerById(customerId);
      CustomerModel? customer;
      if (response['data'] != null) {
        customer = CustomerModel.fromJson(response['data'] as Map<String, dynamic>);
      }
      state = state.copyWith(isLoading: false, customer: customer);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }
}

final customerDetailProvider = StateNotifierProvider.family<
    CustomerDetailNotifier, CustomerDetailState, String>((ref, customerId) {
  final notifier = CustomerDetailNotifier(ref.watch(customerServiceProvider));
  notifier.loadCustomer(customerId);
  return notifier;
});

