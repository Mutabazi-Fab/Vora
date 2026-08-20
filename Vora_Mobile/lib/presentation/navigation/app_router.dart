import 'package:go_router/go_router.dart';

import '../../data/models/enums.dart';
import '../../logic/auth_bloc/auth_bloc.dart';
import '../../logic/auth_bloc/auth_state.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/driver/document_upload_screen.dart';
import '../screens/driver/driver_dashboard_screen.dart';
import '../screens/driver/work_schedule_screen.dart';
import '../screens/passenger/book_ride_screen.dart';
import '../screens/passenger/live_map_screen.dart';
import '../screens/passenger/passenger_home_screen.dart';
import '../screens/passenger/referrals_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/splash_screen.dart';
import 'app_shell.dart';
import 'go_router_refresh_stream.dart';

/// Route path constants, shared by the router and every `context.go(...)`
/// call site so paths are never hand-typed twice.
abstract final class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';

  // Passenger tabs (spec §5B)
  static const home = '/home';
  static const book = '/book';
  static const map = '/map';
  static const referrals = '/referrals';

  // Driver tabs (spec §5C)
  static const dashboard = '/dashboard';
  static const documents = '/documents';
  static const hours = '/hours';

  // Shared
  static const profile = '/profile';
}

/// Builds the app's role-guarded router. Auth state drives the `redirect`
/// guard: unauthenticated users are bounced to /login, authenticated users
/// are kept out of /login and /register, and `refreshListenable` re-runs
/// that guard every time `authBloc`'s state changes (login, logout, mode
/// switch, session restore).
GoRouter buildAppRouter(AuthBloc authBloc) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (context, state) {
      final authState = authBloc.state;
      final location = state.matchedLocation;
      final isAuthRoute =
          location == AppRoutes.login || location == AppRoutes.register;
      final isSplash = location == AppRoutes.splash;

      switch (authState.status) {
        case AuthStatus.unknown:
          return isSplash ? null : AppRoutes.splash;
        case AuthStatus.authenticating:
          // Let whatever screen is in flight (login/register/profile) keep
          // showing its own loading state instead of bouncing mid-request.
          return null;
        case AuthStatus.unauthenticated:
          return isAuthRoute ? null : AppRoutes.login;
        case AuthStatus.authenticated:
          if (isAuthRoute || isSplash) {
            return authState.user!.activeMode == UserMode.driver
                ? AppRoutes.dashboard
                : AppRoutes.home;
          }
          return null;
      }
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const PassengerHomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.book,
            builder: (context, state) => const BookRideScreen(),
          ),
          GoRoute(
            path: AppRoutes.map,
            builder: (context, state) => const LiveMapScreen(),
          ),
          GoRoute(
            path: AppRoutes.referrals,
            builder: (context, state) => const ReferralsScreen(),
          ),
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (context, state) => const DriverDashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.documents,
            builder: (context, state) => const DocumentUploadScreen(),
          ),
          GoRoute(
            path: AppRoutes.hours,
            builder: (context, state) => const WorkScheduleScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  );
}
