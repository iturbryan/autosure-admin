import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/applications/presentation/screens/applications_list_screen.dart';
import '../../features/applications/presentation/screens/application_detail_screen.dart';
import '../../features/kyc_review/presentation/screens/kyc_review_screen.dart';
import '../../features/vehicles/presentation/screens/vehicles_list_screen.dart';
import '../../features/vehicles/presentation/screens/vehicle_detail_screen.dart';
import '../../features/loans/presentation/screens/loans_list_screen.dart';
import '../../features/loans/presentation/screens/loan_detail_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/customers/presentation/screens/customers_list_screen.dart';
import '../../features/customers/presentation/screens/customer_detail_screen.dart';
import '../../features/reports/presentation/screens/reports_analytics_screen.dart';
import '../../features/audit/presentation/screens/audit_logs_screen.dart';
import '../../features/payments/presentation/screens/payments_screen.dart';
import '../../features/approvals/presentation/screens/approvals_screen.dart';
import '../../features/users/presentation/screens/users_list_screen.dart';
import '../../features/users/presentation/screens/user_detail_screen.dart';
import '../../features/call_logs/presentation/screens/call_logs_screen.dart';
import '../../features/auctioneers/presentation/screens/auctioneers_list_screen.dart';
import '../../features/auctioneers/presentation/screens/auctioneer_detail_screen.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/more_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final _dashboardKey = GlobalKey<NavigatorState>(debugLabel: 'dashboard');
final _applicationsKey = GlobalKey<NavigatorState>(debugLabel: 'applications');
final _vehiclesKey = GlobalKey<NavigatorState>(debugLabel: 'vehicles');
final _loansKey = GlobalKey<NavigatorState>(debugLabel: 'loans');
final _moreKey = GlobalKey<NavigatorState>(debugLabel: 'more');

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/login',
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isLoggedIn = authState.status == AuthStatus.authenticated;
      final isLoggingIn = state.matchedLocation == '/login';

      if (!isLoggedIn && !isLoggingIn) {
        return '/login';
      }
      if (isLoggedIn && isLoggingIn) {
        return '/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const LoginScreen(),
      ),

      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: _dashboardKey,
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _applicationsKey,
            routes: [
              GoRoute(
                path: '/applications',
                builder: (context, state) {
                  final status = state.uri.queryParameters['status'];
                  return ApplicationsListScreen(initialStatus: status);
                },
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _vehiclesKey,
            routes: [
              GoRoute(
                path: '/vehicles',
                builder: (context, state) => const VehiclesListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _loansKey,
            routes: [
              GoRoute(
                path: '/loans',
                builder: (context, state) {
                  final filter = state.uri.queryParameters['filter'];
                  return LoansListScreen(initialFilter: filter);
                },
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _moreKey,
            routes: [
              GoRoute(
                path: '/more',
                builder: (context, state) => const MoreScreen(),
              ),
            ],
          ),
        ],
      ),

      // Detail routes (full screen, outside shell)
      GoRoute(
        path: '/applications/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ApplicationDetailScreen(applicationId: id);
        },
      ),
      GoRoute(
        path: '/kyc-review/:customerId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final customerId = state.pathParameters['customerId']!;
          return KycReviewScreen(customerId: customerId);
        },
      ),
      GoRoute(
        path: '/vehicles/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return VehicleDetailScreen(vehicleId: id);
        },
      ),
      GoRoute(
        path: '/loans/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return LoanDetailScreen(loanId: id);
        },
      ),
      GoRoute(
        path: '/loans/:id/payments',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final customerName = state.uri.queryParameters['customer'];
          return PaymentsScreen(loanId: id, customerName: customerName);
        },
      ),
      GoRoute(
        path: '/notifications',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/customers',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CustomersListScreen(),
      ),
      GoRoute(
        path: '/customers/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return CustomerDetailScreen(customerId: id);
        },
      ),
      GoRoute(
        path: '/reports',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ReportsAnalyticsScreen(),
      ),
      GoRoute(
        path: '/audit',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AuditLogsScreen(),
      ),
      GoRoute(
        path: '/approvals',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ApprovalsScreen(),
      ),
      GoRoute(
        path: '/users',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const UsersListScreen(),
      ),
      GoRoute(
        path: '/users/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return UserDetailScreen(userId: id);
        },
      ),
      GoRoute(
        path: '/call-logs',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final loanId = state.uri.queryParameters['loanId'];
          final customerId = state.uri.queryParameters['customerId'];
          final customerName = state.uri.queryParameters['customerName'];
          return CallLogsScreen(
            loanId: loanId,
            customerId: customerId,
            customerName: customerName,
          );
        },
      ),
      GoRoute(
        path: '/auctioneers',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AuctioneersListScreen(),
      ),
      GoRoute(
        path: '/auctioneers/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return AuctioneerDetailScreen(auctioneerId: id);
        },
      ),
    ],
  );
});

