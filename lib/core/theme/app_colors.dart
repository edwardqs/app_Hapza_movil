import 'package:flutter/material.dart';

class AppColors {
  // Prevent instantiation
  AppColors._();

  static const Color primaryRed = Color(0xFFCB032D);
  static const Color secondaryRed = Color(0xFFED4C4C);
  static const Color purpleMaroon = Color(0xFF6C1D4B);
  static const Color deepPurple = Color(0xFF3C2A5B);
  static const Color darkBlue = Color(0xFF263C5E);

  // Semantic aliases
  static const Color primary = primaryRed;
  static const Color accent = secondaryRed;
  static const Color background = Color(0xFFF5F5F5); // Light grey for contrast
  static const Color surface = Colors.white;
  static const Color textPrimary = deepPurple;
  static const Color textSecondary = darkBlue;
}
