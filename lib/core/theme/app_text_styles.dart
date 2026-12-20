import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle displayLarge({Color? color}) => GoogleFonts.spaceGrotesk(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.9,
        height: 1.06,
        color: color ?? AppColors.primaryText,
      );

  static TextStyle displayMedium({Color? color}) => GoogleFonts.spaceGrotesk(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        height: 1.12,
        color: color ?? AppColors.primaryText,
      );

  static TextStyle headlineLarge({Color? color}) => GoogleFonts.spaceGrotesk(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.35,
        height: 1.2,
        color: color ?? AppColors.primaryText,
      );

  static TextStyle headlineMedium({Color? color}) => GoogleFonts.spaceGrotesk(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        height: 1.25,
        color: color ?? AppColors.primaryText,
      );

  static TextStyle titleLarge({Color? color}) => GoogleFonts.spaceGrotesk(
        fontSize: 15.5,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.15,
        height: 1.3,
        color: color ?? AppColors.primaryText,
      );

  static TextStyle titleMedium({Color? color}) => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: color ?? AppColors.primaryText,
      );

  static TextStyle bodyLarge({Color? color}) => GoogleFonts.inter(
        fontSize: 14.5,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: color ?? AppColors.primaryText,
      );

  static TextStyle bodyMedium({Color? color}) => GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: color ?? AppColors.secondaryText,
      );

  static TextStyle bodySmall({Color? color}) => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.38,
        color: color ?? AppColors.secondaryText,
      );

  static TextStyle caption({Color? color}) => GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: 1.35,
        color: color ?? AppColors.mutedText,
      );

  static TextStyle label({Color? color}) => GoogleFonts.inter(
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
        color: color ?? AppColors.mutedText,
      );

  /// Condensed editorial numerals for match scores & telemetry counters.
  static TextStyle scoreboard({
    double fontSize = 28,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
  }) =>
      GoogleFonts.barlowCondensed(
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: -0.3,
        height: 1.0,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: color ?? AppColors.primaryText,
      );

  /// Structured condensed metadata numerals (dates, jersey #, clock periods).
  static TextStyle mono({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w600,
    Color? color,
  }) =>
      GoogleFonts.barlowCondensed(
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: 0.25,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: color ?? AppColors.primaryText,
      );
}
