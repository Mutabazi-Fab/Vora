import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/enums.dart';
import '../../logic/auth_bloc/auth_bloc.dart';
import '../../logic/auth_bloc/auth_state.dart';
import 'app_router.dart';

class _NavDestination {
  final String path;
  final String label;
  final IconData icon;

  const _NavDestination({
    required this.path,
    required this.label,
    required this.icon,
  });
}

const _passengerDestinations = [
  _NavDestination(path: AppRoutes.home, label: 'Home', icon: Icons.home_outlined),
  _NavDestination(
    path: AppRoutes.book,
    label: 'Book Ride',
    icon: Icons.two_wheeler_outlined,
  ),
  _NavDestination(path: AppRoutes.map, label: 'Map', icon: Icons.map_outlined),
  _NavDestination(
    path: AppRoutes.referrals,
    label: 'Referrals',
    icon: Icons.card_giftcard_outlined,
  ),
  _NavDestination(
    path: AppRoutes.profile,
    label: 'Profile',
    icon: Icons.person_outline,
  ),
];

const _driverDestinations = [
  _NavDestination(
    path: AppRoutes.dashboard,
    label: 'Dashboard',
    icon: Icons.dashboard_outlined,
  ),
  _NavDestination(
    path: AppRoutes.documents,
    label: 'Documents',
    icon: Icons.badge_outlined,
  ),
  _NavDestination(
    path: AppRoutes.hours,
    label: 'Hours',
    icon: Icons.calendar_month_outlined,
  ),
  _NavDestination(
    path: AppRoutes.profile,
    label: 'Profile',
    icon: Icons.person_outline,
  ),
];

/// The role-guarded bottom nav shell (spec Phase 2: "conditional tabs —
/// Book Ride tab for Passenger mode, Hours tab for Driver mode").
class AppShell extends StatelessWidget {
  final Widget child;

  const AppShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (previous, current) =>
          previous.user?.activeMode != current.user?.activeMode,
      builder: (context, state) {
        final isDriver = state.user?.activeMode == UserMode.driver;
        final destinations = isDriver
            ? _driverDestinations
            : _passengerDestinations;

        final location = GoRouterState.of(context).matchedLocation;
        var currentIndex = destinations.indexWhere(
          (d) => d.path == location,
        );
        if (currentIndex == -1) currentIndex = 0;

        return Scaffold(
          body: child,
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: (index) => context.go(destinations[index].path),
            items: [
              for (final destination in destinations)
                BottomNavigationBarItem(
                  icon: Icon(destination.icon),
                  label: destination.label,
                ),
            ],
          ),
        );
      },
    );
  }
}
