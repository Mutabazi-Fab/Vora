import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_styles.dart';
import '../../../logic/auth_bloc/auth_bloc.dart';
import '../../../logic/auth_bloc/auth_state.dart';
import '../../common_widgets/glass_card.dart';

final _rwfFormat = NumberFormat.decimalPattern('en_US');

/// spec §5B.4 "Referrals & Credits Screen".
class ReferralsScreen extends StatelessWidget {
  const ReferralsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Referrals & Credits')),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          final user = state.user;
          if (user == null) return const SizedBox.shrink();

          return ListView(
            padding: AppStyles.screenPadding,
            children: [
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Your Referral Code', style: AppStyles.heading(size: 16)),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 18,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.lightMintSoft,
                        borderRadius: BorderRadius.circular(
                          AppStyles.radiusSm,
                        ),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            user.referralCode ?? '—',
                            style: AppStyles.heading(
                              size: 18,
                              color: AppColors.forestTeal,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.copy_outlined),
                            tooltip: 'Copy code',
                            onPressed: user.referralCode == null
                                ? null
                                : () {
                                    Clipboard.setData(
                                      ClipboardData(text: user.referralCode!),
                                    );
                                    ScaffoldMessenger.of(context)
                                      ..hideCurrentSnackBar()
                                      ..showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Referral code copied',
                                          ),
                                        ),
                                      );
                                  },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Share this code — friends who sign up with it earn '
                      'you ride credit.',
                      style: AppStyles.body(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Credit Balance', style: AppStyles.heading(size: 16)),
                    const SizedBox(height: 8),
                    Text(
                      'RWF ${_rwfFormat.format(user.creditBalanceRwf)}',
                      style: AppStyles.heading(
                        size: 28,
                        color: AppColors.emerald,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
