import 'package:flutter/services.dart';

/// Lightweight haptic helper that degrades gracefully on platforms without haptics.
class AppHaptics {
  AppHaptics._();

  static void light() {
    HapticFeedback.lightImpact();
  }

  static void medium() {
    HapticFeedback.mediumImpact();
  }

  static void selection() {
    HapticFeedback.selectionClick();
  }
}
