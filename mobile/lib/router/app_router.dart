import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/models/salon.dart';
import '../core/theme/app_tokens.dart';
import '../features/admin/admin_shell.dart';
import '../features/admin/clients_screen.dart';
import '../features/admin/wallet_screen.dart';
import '../features/admin/order_detail_screen.dart';
import '../features/admin/employee_detail_screen.dart';
import '../features/auth/auth_controller.dart';
import '../features/auth/client_join_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/pending_screen.dart';
import '../features/client_booking/booking_flow_screen.dart';
import '../features/client_booking/booking_success_screen.dart';
import '../features/client_booking/client_shell.dart';
import '../features/client_booking/hours_details_screen.dart';
import '../features/client_booking/lookup_screen.dart';
import '../features/chat/chat_screen.dart';
import '../features/employee/booking_detail_screen.dart';
import '../features/employee/employee_shell.dart';
import '../features/entry/entry_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/splash/splash_screen.dart';
import '../features/staff/staff_booking.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);
  ref.onDispose(refresh.dispose);
  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) =>
        redirectFor(ref.read(authControllerProvider), state.uri.path),
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: SplashScreen()),
      ),
      GoRoute(
        path: '/',
        pageBuilder: (context, state) => _page(state, const EntryScreen()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => _page(state, const LoginScreen()),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (context, state) =>
            _page(state, const ClientJoinScreen(forEmployee: true)),
      ),
      GoRoute(
        path: '/pending',
        pageBuilder: (context, state) => _page(state, const PendingScreen()),
      ),
      GoRoute(
        path: '/settings',
        pageBuilder: (context, state) => _page(state, const SettingsScreen()),
      ),
      GoRoute(
        path: '/chat/:bookingId',
        pageBuilder: (context, state) => _page(
          state,
          ChatScreen(
            bookingId: state.pathParameters['bookingId'] ?? '',
            title: state.uri.queryParameters['title'],
            avatarUrl: state.uri.queryParameters['photo'],
          ),
        ),
      ),
      GoRoute(
        path: '/client',
        pageBuilder: (context, state) => _page(state, const ClientShell()),
        routes: [
          GoRoute(
            path: 'join',
            pageBuilder: (context, state) =>
                _page(state, const ClientJoinScreen()),
          ),
          GoRoute(
            path: 'book',
            pageBuilder: (context, state) =>
                _page(state, const BookingFlowScreen()),
          ),
          GoRoute(
            path: 'booked',
            pageBuilder: (context, state) =>
                _page(state, const BookingSuccessScreen()),
          ),
          GoRoute(
            path: 'lookup',
            pageBuilder: (context, state) => _page(
              state,
              LookupScreen(
                initialCode: state.uri.queryParameters['code'],
                initialPhone: state.uri.queryParameters['phone'],
              ),
            ),
          ),
          GoRoute(
            path: 'hours',
            pageBuilder: (context, state) {
              final salon = state.extra;
              if (salon is! Salon) {
                return _page(state, const ClientShell());
              }
              return _page(state, HoursDetailsScreen(salon: salon));
            },
          ),
        ],
      ),
      GoRoute(
        path: '/employee',
        pageBuilder: (context, state) => _page(state, const EmployeeShell()),
        routes: [
          GoRoute(
            path: 'booking',
            pageBuilder: (context, state) {
              final booking = state.extra;
              if (booking is! StaffBooking) {
                return _page(state, const EmployeeShell());
              }
              return _page(state, BookingDetailScreen(booking: booking));
            },
          ),
        ],
      ),
      GoRoute(
        path: '/admin',
        pageBuilder: (context, state) => _page(state, const AdminShell()),
        routes: [
          GoRoute(
            path: 'wallet',
            pageBuilder: (context, state) => _page(state, const WalletScreen()),
          ),
          GoRoute(
            path: 'clients',
            pageBuilder: (context, state) =>
                _page(state, const ClientsScreen()),
          ),
          GoRoute(
            path: 'order',
            pageBuilder: (context, state) {
              final booking = state.extra;
              if (booking is! StaffBooking) {
                return _page(state, const AdminShell());
              }
              return _page(state, OrderDetailScreen(booking: booking));
            },
          ),
          GoRoute(
            path: 'employee/:id',
            pageBuilder: (context, state) => _page(
              state,
              EmployeeDetailScreen(id: state.pathParameters['id'] ?? ''),
            ),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

String? redirectFor(AuthState auth, String location) {
  if (!auth.ready) return location == '/splash' ? null : '/splash';
  if (location == '/splash') return homeFor(auth);
  final role = auth.user?.role;
  final loggedIn = auth.isAuthenticated;
  if (location.startsWith('/chat/')) {
    return loggedIn ? null : '/';
  }
  if (location.startsWith('/employee')) {
    if (role == 'employee') return null;
    return role == 'admin' ? '/admin' : '/';
  }
  if (location == '/client/join') {
    if (role == 'client') return '/client';
    return null;
  }
  if (location.startsWith('/client')) {
    if (role == 'client') return null;
    return '/';
  }
  if (location.startsWith('/admin')) {
    if (role == 'admin') return null;
    return role == 'employee' ? '/employee' : '/';
  }
  final authScreen =
      location == '/login' || location == '/register' || location == '/pending';
  if (loggedIn && authScreen) {
    if (role == 'client' && location == '/login') return null;
    return homeFor(auth);
  }
  return null;
}

CustomTransitionPage<void> _page(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: AppMotion.normal,
    reverseTransitionDuration: AppMotion.fast,
    child: child,
    transitionsBuilder: (context, animation, secondary, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: AnimatedBuilder(
          animation: curved,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, (1 - curved.value) * AppMotion.slide),
              child: child,
            );
          },
          child: child,
        ),
      );
    },
  );
}

class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(this.ref) {
    ref.listen<AuthState>(authControllerProvider, (_, _) => notifyListeners());
  }

  final Ref ref;
}
