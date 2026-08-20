import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';

/// Placeholder body for screens not yet built out (Phase 4/5 of the
/// implementation roadmap), so the role-guarded shell/bottom nav is fully
/// navigable end-to-end before those screens land.
class ComingSoonView extends StatelessWidget {
  final String title;
  final IconData icon;
  final String phaseNote;

  const ComingSoonView({
    super.key,
    required this.title,
    required this.icon,
    required this.phaseNote,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: AppStyles.screenPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.forestTeal),
            const SizedBox(height: 16),
            Text(title, style: AppStyles.heading(size: 20)),
            const SizedBox(height: 8),
            Text(
              phaseNote,
              textAlign: TextAlign.center,
              style: AppStyles.body(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
