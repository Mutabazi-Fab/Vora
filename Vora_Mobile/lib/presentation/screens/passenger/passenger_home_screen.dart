import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_styles.dart';
import '../../../logic/auth_bloc/auth_bloc.dart';
import '../../../logic/auth_bloc/auth_event.dart';
import '../../../logic/auth_bloc/auth_state.dart';
import '../../common_widgets/custom_button.dart';
import '../../common_widgets/glass_card.dart';
import '../../common_widgets/stats_card.dart';
import '../../navigation/app_router.dart';

final _rwfFormat = NumberFormat.decimalPattern('en_US');

/// spec §5B.1 "Home Dashboard Screen".
class PassengerHomeScreen extends StatelessWidget {
  const PassengerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vora')),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          final user = state.user;
          if (user == null) return const SizedBox.shrink();
          final stats = user.passengerStats;

          return RefreshIndicator(
            onRefresh: () async => context.read<AuthBloc>().add(
              const AuthUserRefreshRequested(),
            ),
            child: ListView(
              padding: AppStyles.screenPadding,
              children: [
                Text('Welcome, ${user.name}', style: AppStyles.heading(size: 22)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: StatsCard(
                        label: 'Rides Taken',
                        value: '${stats.ridesTaken}',
                        icon: Icons.directions_car_filled_outlined,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatsCard(
                        label: 'Weekly Spent',
                        value: 'RWF ${_rwfFormat.format(stats.weeklySpentRwf)}',
                        icon: Icons.calendar_view_week_outlined,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatsCard(
                        label: 'Monthly Spent',
                        value: 'RWF ${_rwfFormat.format(stats.monthlySpentRwf)}',
                        icon: Icons.calendar_month_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                CustomButton(
                  label: 'Book Another Ride',
                  icon: Icons.add_road,
                  onPressed: () => context.go(AppRoutes.book),
                ),
                const SizedBox(height: 24),
                Text('Recent Activity', style: AppStyles.heading(size: 16)),
                const SizedBox(height: 10),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.history,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No recent trips to show yet.',
                        style: AppStyles.body(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Book a ride to see your route history and fare '
                        'receipts here.',
                        style: AppStyles.body(
                          size: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
