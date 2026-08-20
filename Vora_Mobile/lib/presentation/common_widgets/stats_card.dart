import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';
import 'glass_card.dart';

/// One tile in an analytics row (spec §5B.1 "Rides Taken / Weekly Spent /
/// Monthly Spent", §5C.1 "Trips Completed / Weekly Earnings / Monthly
/// Earnings").
class StatsCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const StatsCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.emerald, size: 22),
          const SizedBox(height: 10),
          Text(value, style: AppStyles.heading(size: 20)),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppStyles.body(size: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
