import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary palette – warm, motivating
  static const Color primary = Color(0xFFE85D3A);       // Warm orange-red (flame)
  static const Color primaryDark = Color(0xFFD14425);
  static const Color primaryLight = Color(0xFFFF8A65);

  // Neutral palette – sérieux, minimaliste
  static const Color background = Color(0xFFF8F6F3);     // Warm off-white
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF0EDE8);

  // Text
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF6B6B6B);
  static const Color textTertiary = Color(0xFF9E9E9E);

  // Accent
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFE53935);
  static const Color warning = Color(0xFFFFA726);

  // Streak flame gradient
  static const Color flameStart = Color(0xFFFF6B35);
  static const Color flameEnd = Color(0xFFE85D3A);

  // Card & borders
  static const Color cardBorder = Color(0xFFE8E4DF);
  static const Color divider = Color(0xFFEEEBE6);

  // Badges
  static const Color badgeBronze = Color(0xFFCD7F32);
  static const Color badgeSilver = Color(0xFFC0C0C0);
  static const Color badgeGold = Color(0xFFFFD700);
}
