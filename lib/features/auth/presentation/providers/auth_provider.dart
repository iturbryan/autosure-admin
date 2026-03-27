import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:autosure_admin/core/constants/app_constants.dart';
import 'package:autosure_admin/core/network/api_client.dart';
import 'package:autosure_admin/features/auth/data/auth_service.dart';
import 'package:autosure_admin/features/auth/data/models/auth_response.dart';
import 'package:autosure_admin/features/auth/data/models/user_model.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthState {
  final AuthStatus status;
  final UserModel? user;
  final String? errorMessage;
  final String? role;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
    this.role,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? errorMessage,
    String? role,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage,
      role: role ?? this.role,
    );
  }

  bool get isAdmin => role == AppConstants.roleAdmin;
  bool get isDealerAgent => role == AppConstants.roleDealerAgent;
  bool get isRiskOfficer => role == AppConstants.roleRiskOfficer;

  bool hasPermission(String permission) {
    switch (permission) {
      case 'view_applications':
        return true; // All roles
      case 'review_documents':
        return isAdmin || isDealerAgent;
      case 'view_risk_scores':
        return isAdmin || isRiskOfficer;
      case 'approve_reject':
        return isAdmin || isRiskOfficer;
      case 'manage_loans':
        return isAdmin;
      case 'manage_vehicles':
        return isAdmin || isDealerAgent;
      case 'send_alerts':
        return isAdmin;
      case 'view_audit':
        return isAdmin;
      default:
        return false;
    }
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;
  final Ref _ref;

  AuthNotifier(this._authService, this._ref) : super(const AuthState());

  Future<void> checkAuth() async {
    final storage = _ref.read(secureStorageProvider);
    final token = await storage.read(key: AppConstants.accessTokenKey);
    final role = await storage.read(key: AppConstants.userRoleKey);

    if (token != null && token.isNotEmpty) {
      state = state.copyWith(
        status: AuthStatus.authenticated,
        role: role,
      );
      // Try to load profile in background
      _loadProfile();
    } else {
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);

    try {
      final response = await _authService.login(
        email: email,
        password: password,
      );

      if (response['success'] == true && response['data'] != null) {
        final authData = AuthResponse.fromJson(
          response['data'] as Map<String, dynamic>,
        );

        // Store tokens securely
        final storage = _ref.read(secureStorageProvider);
        await storage.write(
          key: AppConstants.accessTokenKey,
          value: authData.accessToken,
        );
        await storage.write(
          key: AppConstants.refreshTokenKey,
          value: authData.refreshToken,
        );
        if (authData.role != null) {
          await storage.write(
            key: AppConstants.userRoleKey,
            value: authData.role!,
          );
        }
        if (authData.userId != null) {
          await storage.write(
            key: AppConstants.userIdKey,
            value: authData.userId!,
          );
        }
        if (authData.email != null) {
          await storage.write(
            key: AppConstants.userEmailKey,
            value: authData.email!,
          );
        }
        if (authData.name != null) {
          await storage.write(
            key: AppConstants.userNameKey,
            value: authData.name!,
          );
        }

        state = state.copyWith(
          status: AuthStatus.authenticated,
          role: authData.role,
        );

        // Load full profile in background
        _loadProfile();
      } else {
        state = state.copyWith(
          status: AuthStatus.error,
          errorMessage: response['message'] ?? 'Login failed',
        );
      }
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  Future<void> _loadProfile() async {
    try {
      final response = await _authService.getProfile();
      if (response['data'] != null) {
        final user = UserModel.fromJson(
          response['data'] as Map<String, dynamic>,
        );
        final storage = _ref.read(secureStorageProvider);
        if (user.role != null) {
          await storage.write(key: AppConstants.userRoleKey, value: user.role!);
        }
        state = state.copyWith(user: user, role: user.role ?? state.role);
      }
    } catch (_) {
      // Silently fail - profile loading is not critical
    }
  }

  Future<void> logout() async {
    try {
      await _authService.logout();
    } catch (_) {
      // Continue with local logout even if API call fails
    }

    final storage = _ref.read(secureStorageProvider);
    await storage.delete(key: AppConstants.accessTokenKey);
    await storage.delete(key: AppConstants.refreshTokenKey);
    await storage.delete(key: AppConstants.userRoleKey);
    await storage.delete(key: AppConstants.userIdKey);
    await storage.delete(key: AppConstants.userEmailKey);
    await storage.delete(key: AppConstants.userNameKey);

    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(authServiceProvider), ref);
});
