import 'package:flutter/material.dart';

class AppColors {
  // Light Theme Colors
  static const lightBackground = Color(0xFFF8F9FC);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceLight = Color(0xFFF5F7FF);
  static const lightSurfaceCard = Color(0xFFFFFFFF);

  // Light Primary colors
  static const lightPrimaryDark = Color(0xFF2D3561);
  static const lightPrimaryMid = Color(0xFF5E72E4);
  static const lightPrimaryLight = Color(0xFF7889F5);

  // Light Text colors
  static const lightTextPrimary = Color(0xFF1A1F3A);
  static const lightTextSecondary = Color(0xFF4A5270);
  static const lightTextMuted = Color(0xFF707A99);
  static const lightTextDisabled = Color(0xFFB8BFDB);

  // Light Borders
  static const lightBorderLight = Color(0xFFE8EAF6);
  static const lightBorderMedium = Color(0xFFC0C5D8);

  // Dark Theme Colors (existing colors)
  static const background = Color(0xFF0B0E1D);
  static const surface = Color(0xFF141829);
  static const surfaceLight = Color(0xFF1C2137);
  static const surfaceCard = Color(0xFF1E2544);

  // Primary gradient colors
  static const primaryDark = Color(0xFF1A1F3A);
  static const primaryMid = Color(0xFF2D3561);
  static const primaryLight = Color(0xFF4A5282);

  // Accent colors
  static const accent = Color(0xFF5E72E4);
  static const accentLight = Color(0xFF7889F5);
  static const cyan = Color(0xFF3FECF6);
  static const cyanLight = Color(0xFF6FF4FB);

  // Status colors
  static const success = Color(0xFF00D9A3);
  static const warning = Color(0xFFFFA726);
  static const error = Color(0xFFFF5252);
  static const occupied = Color(0xFFFF4757);

  // Metallic colors
  static const silver = Color(0xFFC0C5D8);
  static const silverLight = Color(0xFFE8EAF6);
  static const gold = Color(0xFFFFD700);
  static const bronze = Color(0xFFCD7F32);

  // Text colors
  static const textPrimary = Color(0xFFF8F9FC);
  static const textSecondary = Color(0xFFB8BFDB);
  static const textMuted = Color(0xFF707A99);
  static const textDisabled = Color(0xFF4A5270);

  // Borders
  static const borderLight = Color(0x33FFFFFF);
  static const borderMedium = Color(0x55FFFFFF);

  // Overlays
  static const overlay = Color(0x80000000);
  static const glassFrost = Color(0x1AFFFFFF);

  // Gradients
  static const premiumGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF667EEA), Color(0xFF764BA2), Color(0xFFA8C0F0)],
    stops: [0.0, 0.5, 1.0],
  );
  static const LinearGradient errorGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF8A80), Color(0xFFFF5252), Color(0xFFD32F2F)],
    stops: [0.0, 0.5, 1.0],
  );

  static const metalGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF3D4461), Color(0xFF2A2F48), Color(0xFF1C2137)],
  );

  static const LinearGradient cyanGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [cyanLight, cyan],
  );

  static const glassGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x33FFFFFF), Color(0x11FFFFFF)],
  );

  static const accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF5E72E4), Color(0xFF3FECF6)],
  );

  static const cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E2544), Color(0xFF141829)],
  );

  // Light theme gradients
  static const lightCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFF5F7FF)],
  );

  static const lightPremiumGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF5E72E4), Color(0xFF3FECF6), Color(0xFF5E72E4)],
    stops: [0.0, 0.5, 1.0],
  );
}
