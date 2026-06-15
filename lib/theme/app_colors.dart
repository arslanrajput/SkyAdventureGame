import 'package:flutter/material.dart';

/// SkyTrail design palette matched to reference screenshots.
class AppColors {
  static const background = Color(0xFFEAF6FF);
  static const backgroundTop = Color(0xFFD0EFFF);
  static const backgroundBottom = Color(0xFFF4FBF8);
  static const foreground = Color(0xFF1D3557);
  static const card = Color(0xFFFFFFFF);
  static const primary = Color(0xFF0091EA);
  static const primaryDark = Color(0xFF0081E3);
  static const primaryForeground = Color(0xFFFFFFFF);
  static const secondary = Color(0xFFE3F2FD);
  static const secondaryForeground = Color(0xFF0081E3);
  static const muted = Color(0xFFEEF3F8);
  static const mutedForeground = Color(0xFF7A869A);
  static const accent = Color(0xFFFFB84D);
  static const accentForeground = Color(0xFF5C4A1E);
  static const destructive = Color(0xFFE57373);
  static const success = Color(0xFF5CB85C);
  static const star = Color(0xFFFFD54F);
  static const border = Color(0xFFD6E8F7);
  static const borderLight = Color(0xFFE8F2FA);
  static const foxOrange = Color(0xFFFF8C42);
  static const foxLight = Color(0xFFFFB366);
  static const scorePill = Color(0xFFD9C48A);
  static const scorePillText = Color(0xFF5C4520);
  static const playerCardBg = Color(0xFFE8F4FD);
  static const rankSilver = Color(0xFFC8D2DC);
  static const rankBronze = Color(0xFFFFF0B3);
  static const trailBox = Color(0xFFD4EDFF);
  static const bridgeOrange = Color(0xFFFF9F43);
  static const resultsScoreBg = Color(0xFFE1F5FE);
  static const resultsBadgeBg = Color(0xFFFFF9C4);
  static const scoreValue = Color(0xFF0088E8);
  static const homePlayButton = Color(0xFF4DA3FF);

  static const chart1 = primary;
  static const chart2 = Color(0xFFFF9F6B);
  static const chart3 = success;
  static const chart4 = star;
  static const chart5 = destructive;

  static Color levelColor(int levelId) {
    switch (levelId) {
      case 1:
        return chart3;
      case 2:
        return primary;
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
