import 'package:flutter/material.dart';

/// Luxury Monochrome 60 / 30 / 10 Color System for the Field Hockey Platform.
/// 60% deep black (#080808 / #111111)
/// 30% graphite & charcoal (#191919 / #242424)
/// 10% crisp white accents (#FFFFFF)
class AppColors {
  AppColors._();

  // 60% — Deep Black Backgrounds
  static const Color primaryBackground = Color(0xFF080808);
  static const Color secondaryBackground = Color(0xFF111111);

  // 30% — Graphite & Charcoal Surfaces
  static const Color secondarySurface = Color(0xFF191919);
  static const Color elevatedSurface = Color(0xFF242424);

  // 10% — Pure White Accents & Primary Actions
  static const Color accentWhite = Color(0xFFFFFFFF);
  static const Color primaryButton = Color(0xFFFFFFFF);
  static const Color primaryButtonText = Color(0xFF080808);
  static const Color onAccent = Color(0xFF080808);

  // Typography & Hairline Borders
  static const Color primaryText = Color(0xFFFFFFFF);
  static const Color secondaryText = Color(0xFFB0B0B0);
  static const Color mutedText = Color(0xFF858585);
  static const Color border = Color(0xFF303030);

  // Restrained Semantic Status Colors (state communication only, never branding)
  static const Color liveIndicator = Color(0xFFD94444);
  static const Color success = Color(0xFF6B9E78);
  static const Color warning = Color(0xFFC29B5C);
  static const Color error = Color(0xFFC95B5B);
}
