import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'colors.dart';

abstract final class AppTheme {
  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: GoogleFonts.manrope().fontFamily,
      scaffoldBackgroundColor: AppColors.sage,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.teal,
        primary: AppColors.teal,
        secondary: AppColors.amber,
        surface: AppColors.sage,
        onSurface: AppColors.ink,
      ),
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.sage,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.ink,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

abstract final class AppText {
  static TextStyle get _m => GoogleFonts.manrope(color: AppColors.ink);

  static TextStyle get hero => _m.copyWith(
        fontSize: 32,
        height: 1.12,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
      );
  static TextStyle get title => _m.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
      );
  static TextStyle get heading =>
      _m.copyWith(fontSize: 18, fontWeight: FontWeight.w800);
  static TextStyle get body =>
      _m.copyWith(fontSize: 15, fontWeight: FontWeight.w700);
  static TextStyle get small => _m.copyWith(
        fontSize: 13,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: AppColors.muted,
      );
  static TextStyle get label => _m.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.4,
        color: AppColors.muted,
      );
  static TextStyle get number => _m.copyWith(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
