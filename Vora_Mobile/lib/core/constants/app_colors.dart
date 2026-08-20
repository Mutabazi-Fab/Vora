import 'package:flutter/material.dart';

/// Design tokens from VORA_MOBILE_FLUTTER_SPEC.md §4.
abstract final class AppColors {
  // Forest Teal (Primary)
  static const Color forestTeal = Color(0xFF163832);
  static const Color forestTealDark = Color(0xFF051F20);

  // Emerald Accent
  static const Color emerald = Color(0xFF3E8E57);
  static const Color emeraldDark = Color(0xFF2D6A4F);

  // Light Mint (Background)
  static const Color lightMint = Color(0xFFDAF1DE);
  static const Color lightMintSoft = Color(0xFFF0F7F2);

  // Glass card background (rgba(255, 255, 255, 0.95))
  static const Color glassCard = Color(0xF2FFFFFF);
  static const Color glassCardBorder = Color(0x33FFFFFF);

  // Danger / SOS
  static const Color danger = Color(0xFFE63946);

  // Neutrals used across screens (not in spec, kept consistent with the palette)
  static const Color textPrimary = Color(0xFF102420);
  static const Color textSecondary = Color(0xFF5A736C);
  static const Color divider = Color(0x1A163832);
}
