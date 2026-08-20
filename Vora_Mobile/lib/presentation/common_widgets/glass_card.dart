import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_styles.dart';

/// Floating "glassmorphic" container used across the app for cards
/// (spec §4: Glass Card Background, `rgba(255, 255, 255, 0.95)`).
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.glassCard,
        borderRadius: BorderRadius.circular(AppStyles.radiusMd),
        border: Border.all(color: AppColors.glassCardBorder),
        boxShadow: AppStyles.glassShadow,
      ),
      child: child,
    );
  }
}
