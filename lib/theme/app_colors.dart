import 'package:flutter/material.dart';

/// Sky-trail theme colors converted from the original OKLCH design tokens.
class AppColors {
  static const background = Color(0xFFF5F8FB);
  static const foreground = Color(0xFF2D3A52);
  static const card = Color(0xFFFAFCFE);
  static const primary = Color(0xFF3B7DD8);
  static const primaryForeground = Color(0xFFFAFCFE);
  static const secondary = Color(0xFFE8EFF5);
  static const secondaryForeground = Color(0xFF3A4A66);
  static const muted = Color(0xFFEEF3F8);
  static const mutedForeground = Color(0xFF6B7A94);
  static const accent = Color(0xFFF5B84A);
  static const accentForeground = Color(0xFF4A3A1A);
  static const destructive = Color(0xFFE04D3D);
  static const success = Color(0xFF4DBF7A);
  static const star = Color(0xFFF5D44A);
  static const border = Color(0xFFD8E3EE);

  static const chart1 = primary;
  static const chart2 = accent;
  static const chart3 = success;
  static const chart4 = star;
  static const chart5 = destructive;

  static Color levelColor(int levelId) {
    switch (levelId) {
      case 1:
        return chart3;
      case 2:
        return chart1;
      case 3:
        return chart2;
      case 4:
        return chart4;
      case 5:
        return chart5;
      default:
        return primary;
    }
  }
}
