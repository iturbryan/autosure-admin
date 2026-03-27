import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/user_service.dart';
import '../../data/models/user_model.dart';

class UsersState {
  final bool isLoading;
  final List<UserModel> users;
  final String? errorMessage;
  final int currentPage;
  final bool hasMore;
  final String? searchQuery;
  final String? roleFilter;

  const UsersState({
    this.isLoading = false,
    this.users = const [],
    this.errorMessage,
    this.currentPage = 0,
    this.hasMore = true,
    this.searchQuery,
    this.roleFilter,
  });

  UsersState copyWith({
    bool? isLoading,
    List<UserModel>? users,
    String? errorMessage,
    int? currentPage,
    bool? hasMore,
    String? searchQuery,
    String? roleFilter,
  }) {
    return UsersState(
      isLoading: isLoading ?? this.isLoading,
      users: users ?? this.users,
      errorMessage: errorMessage,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      searchQuery: searchQuery ?? this.searchQuery,
      roleFilter: roleFilter ?? this.roleFilter,
    );
  }

  List<UserModel> get filteredUsers {
    var result = users;

    if (roleFilter != null && roleFilter!.isNotEmpty) {
      result = result.where((u) {
        return u.effectiveRole.toUpperCase().contains(roleFilter!.toUpperCase());
      }).toList();
    }

    if (searchQuery != null && searchQuery!.isNotEmpty) {
      final q = searchQuery!.toLowerCase();
      result = result.where((u) {
        return u.fullName.toLowerCase().contains(q) ||
            (u.email?.toLowerCase().contains(q) ?? false);
      }).toList();
    }

    return result;
  }
}

class UsersNotifier extends StateNotifier<UsersState> {
  final UserService _service;

  UsersNotifier(this._service) : super(const UsersState());

  Future<void> loadUsers({bool refresh = false}) async {
    if (state.isLoading) return;
    final page = refresh ? 0 : state.currentPage;
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final response = await _service.getUsers(page: page);
      List<UserModel> users = [];

      if (response is List) {
        users = response
            .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response is Map) {
        final data = response['data'];
        if (data is Map && data['content'] != null) {
          users = (data['content'] as List)
              .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
              .toList();
        } else if (data is List) {
          users = data
              .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
              .toList();
        } else if (response['content'] != null && response['content'] is List) {
          users = (response['content'] as List)
              .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }

      state = state.copyWith(
        isLoading: false,
        users: refresh ? users : [...state.users, ...users],
        currentPage: page + 1,
        hasMore: users.length >= 20,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void search(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void filterByRole(String? role) {
    state = state.copyWith(
      roleFilter: role ?? '',
    );
  }

  Future<bool> createUser(Map<String, dynamic> data) async {
    try {
      await _service.createUser(data);
      await loadUsers(refresh: true);
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> updateUser(String id, Map<String, dynamic> data) async {
    try {
      await _service.updateUser(id, data);
      await loadUsers(refresh: true);
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> deleteUser(String id) async {
    try {
      await _service.deleteUser(id);
      await loadUsers(refresh: true);
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> toggleUserStatus(String id, bool enable) async {
    try {
      await _service.toggleUserStatus(id, enable);
      await loadUsers(refresh: true);
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> updateUserRole(String id, String role) async {
    try {
      await _service.updateUserRole(id, role);
      await loadUsers(refresh: true);
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> unlockUser(String id) async {
    try {
      await _service.unlockUser(id);
      await loadUsers(refresh: true);
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> resetPassword(String id) async {
    try {
      await _service.resetUserPassword(id);
      return true;
    } catch (e) {
      debugPrint('Failed to reset password: $e');
      return false;
    }
  }

  Future<void> refresh() => loadUsers(refresh: true);
}

final usersProvider =
    StateNotifierProvider<UsersNotifier, UsersState>((ref) {
  return UsersNotifier(ref.watch(userServiceProvider));
});
