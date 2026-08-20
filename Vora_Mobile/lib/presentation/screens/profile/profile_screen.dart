import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_styles.dart';
import '../../../data/models/enums.dart';
import '../../../logic/auth_bloc/auth_bloc.dart';
import '../../../logic/auth_bloc/auth_event.dart';
import '../../../logic/auth_bloc/auth_state.dart';
import '../../common_widgets/custom_button.dart';
import '../../common_widgets/glass_card.dart';
import '../../navigation/app_router.dart';

/// spec §5B.5: profile details, Role Mode Switcher, and Logout.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightMint,
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: BlocConsumer<AuthBloc, AuthState>(
        listenWhen: (previous, current) =>
            previous.status != current.status ||
            previous.user?.activeMode != current.user?.activeMode,
        listener: (context, state) {
          if (state.errorMessage != null &&
              state.status == AuthStatus.authenticated) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
          // Land the user on the right home screen for their new mode.
          if (state.status == AuthStatus.authenticated) {
            final target = state.user!.activeMode == UserMode.driver
                ? AppRoutes.dashboard
                : AppRoutes.home;
            if (GoRouterState.of(context).matchedLocation ==
                AppRoutes.profile) {
              context.go(target);
            }
          }
        },
        builder: (context, state) {
          final user = state.user;
          if (user == null) return const SizedBox.shrink();
          final isSwitching = state.status == AuthStatus.authenticating;
          final isDriver = user.activeMode == UserMode.driver;

          return ListView(
            padding: AppStyles.screenPadding,
            children: [
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, style: AppStyles.heading(size: 20)),
                    const SizedBox(height: 12),
                    _InfoRow(icon: Icons.email_outlined, label: user.email),
                    _InfoRow(icon: Icons.phone_outlined, label: user.phone),
                    if (user.referralCode != null)
                      _InfoRow(
                        icon: Icons.card_giftcard_outlined,
                        label: user.referralCode!,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Role Mode', style: AppStyles.heading(size: 16)),
                    const SizedBox(height: 4),
                    Text(
                      isDriver
                          ? 'You are currently in Driver mode.'
                          : 'You are currently in Passenger mode.',
                      style: AppStyles.body(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 14),
                    CustomButton(
                      label: isDriver
                          ? 'Switch to Passenger Mode'
                          : 'Switch to Driver Mode',
                      isLoading: isSwitching,
                      icon: isDriver ? Icons.person : Icons.motorcycle,
                      onPressed: () => context.read<AuthBloc>().add(
                        AuthModeSwitchRequested(
                          isDriver ? UserMode.passenger : UserMode.driver,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              CustomButton(
                label: 'Logout',
                isDanger: true,
                onPressed: () =>
                    context.read<AuthBloc>().add(const AuthLogoutRequested()),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Text(label, style: AppStyles.body()),
        ],
      ),
    );
  }
}
