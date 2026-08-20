import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Typography & shared style constants (spec §4: Outfit / Inter).
abstract final class AppStyles {
  static TextStyle heading({
    double size = 24,
    FontWeight weight = FontWeight.w700,
    Color color = AppColors.textPrimary,
  }) => GoogleFonts.outfit(fontSize: size, fontWeight: weight, color: color);

  static TextStyle body({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.textPrimary,
  }) => GoogleFonts.inter(fontSize: size, fontWeight: weight, color: color);

  static const double radiusSm = 10;
  static const double radiusMd = 16;
  static const double radiusLg = 24;

  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: 20,
    vertical: 16,
  );

  static const List<BoxShadow> glassShadow = [
    BoxShadow(color: Color(0x14163832), blurRadius: 24, offset: Offset(0, 8)),
  ];
}
