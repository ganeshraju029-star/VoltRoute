import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF004AC6);
  static const primaryLight = Color(0xFF2563EB);
  static const secondary = Color(0xFF006C49);
  static const secondaryLight = Color(0xFF4EDEA3);
  static const background = Color(0xFFFAF8FF);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceContainer = Color(0xFFEDEDF9);
  static const onSurface = Color(0xFF191B23);
  static const onSurfaceVariant = Color(0xFF434655);
  static const error = Color(0xFFBA1A1A);
  static const warning = Color(0xFFF59E0B);
  static const success = Color(0xFF006C49);

  static const gradientPrimary = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const gradientSecondary = LinearGradient(
    colors: [secondary, secondaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
