import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/auctioneer_service.dart';
import '../../data/models/auctioneer_model.dart';

enum AuctioneerFilter { all, active, inactive }

class AuctioneersState {
  final bool isLoading;
  final List<AuctioneerModel> auctioneers;
  final String? errorMessage;
  final int currentPage;
  final bool hasMore;
  final String? searchQuery;
  final AuctioneerFilter filter;

  const AuctioneersState({
    this.isLoading = false,
    this.auctioneers = const [],
    this.errorMessage,
    this.currentPage = 0,
    this.hasMore = true,
    this.searchQuery,
    this.filter = AuctioneerFilter.all,
  });

  AuctioneersState copyWith({
    bool? isLoading,
    List<AuctioneerModel>? auctioneers,
    String? errorMessage,
    int? currentPage,
    bool? hasMore,
    String? searchQuery,
    AuctioneerFilter? filter,
  }) {
    return AuctioneersState(
      isLoading: isLoading ?? this.isLoading,
      auctioneers: auctioneers ?? this.auctioneers,
      errorMessage: errorMessage,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      searchQuery: searchQuery ?? this.searchQuery,
      filter: filter ?? this.filter,
    );
  }

  List<AuctioneerModel> get filteredAuctioneers {
    var result = auctioneers;

    // Apply active/inactive filter
    switch (filter) {
      case AuctioneerFilter.active:
        result = result.where((a) => a.isActive).toList();
        break;
      case AuctioneerFilter.inactive:
        result = result.where((a) => !a.isActive).toList();
        break;
      case AuctioneerFilter.all:
        break;
    }

    if (searchQuery != null && searchQuery!.isNotEmpty) {
      final q = searchQuery!.toLowerCase();
      result = result.where((a) {
        return a.fullName.toLowerCase().contains(q) ||
            (a.email?.toLowerCase().contains(q) ?? false) ||
            (a.companyName?.toLowerCase().contains(q) ?? false) ||
            (a.licenseNumber?.toLowerCase().contains(q) ?? false) ||
            (a.phoneNumber?.contains(q) ?? false);
      }).toList();
    }
    return result;
  }

  int get activeCount => auctioneers.where((a) => a.isActive).length;
  int get inactiveCount => auctioneers.where((a) => !a.isActive).length;
}

class AuctioneersNotifier extends StateNotifier<AuctioneersState> {
  final AuctioneerService _service;

  AuctioneersNotifier(this._service) : super(const AuctioneersState());

  Future<void> loadAuctioneers({bool refresh = false}) async {
    if (state.isLoading) return;
    final page = refresh ? 0 : state.currentPage;
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final response = await _service.getAuctioneers(page: page);
      List<AuctioneerModel> items = [];

      if (response is List) {
        items = response
            .map((e) => AuctioneerModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response is Map) {
        final data = response['data'];
        if (data is Map && data['content'] != null) {
          items = (data['content'] as List)
              .map((e) => AuctioneerModel.fromJson(e as Map<String, dynamic>))
              .toList();
        } else if (data is List) {
          items = data
              .map((e) => AuctioneerModel.fromJson(e as Map<String, dynamic>))
              .toList();
        } else if (response['content'] != null && response['content'] is List) {
          items = (response['content'] as List)
              .map((e) => AuctioneerModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }

      state = state.copyWith(
        isLoading: false,
        auctioneers: refresh ? items : [...state.auctioneers, ...items],
        currentPage: page + 1,
        hasMore: items.length >= 20,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void search(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setFilter(AuctioneerFilter filter) {
    state = state.copyWith(filter: filter);
  }

  Future<bool> createAuctioneer(Map<String, dynamic> data) async {
    try {
      await _service.createAuctioneer(data);
      await loadAuctioneers(refresh: true);
      return true;
    } catch (e) {
      debugPrint('Failed to create auctioneer: $e');
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> updateAuctioneer(String id, Map<String, dynamic> data) async {
    try {
      await _service.updateAuctioneer(id, data);
      await loadAuctioneers(refresh: true);
      return true;
    } catch (e) {
      debugPrint('Failed to update auctioneer: $e');
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> toggleActive(String id) async {
    try {
      await _service.toggleActive(id);
      await loadAuctioneers(refresh: true);
      return true;
    } catch (e) {
      debugPrint('Failed to toggle auctioneer status: $e');
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> deleteAuctioneer(String id) async {
    try {
      await _service.deleteAuctioneer(id);
      await loadAuctioneers(refresh: true);
      return true;
    } catch (e) {
      debugPrint('Failed to delete auctioneer: $e');
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<void> refresh() => loadAuctioneers(refresh: true);
}

final auctioneersProvider =
    StateNotifierProvider<AuctioneersNotifier, AuctioneersState>((ref) {
  return AuctioneersNotifier(ref.watch(auctioneerServiceProvider));
});
