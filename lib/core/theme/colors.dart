import 'package:flutter/material.dart';

/// App color palette for biometrics dashboard
class AppColors {
  // Prevent instantiation
  AppColors._();

  // Background colors
  static const Color backgroundPrimary = Color(0xFF0A0E27);
  static const Color backgroundSecondary = Color(0xFF151B3D);
  static const Color backgroundTertiary = Color(0xFF1E2749);
  static const Color cardBackground = Color(0xFF1A2038);
  
  // Primary colors
  static const Color primaryBlue = Color(0xFF4A90E2);
  static const Color primaryPurple = Color(0xFF9B59B6);
  static const Color primaryTeal = Color(0xFF1ABC9C);
  
  // Accent colors for different metrics
  static const Color heartRateColor = Color(0xFFE74C3C);
  static const Color stepsColor = Color(0xFF3498DB);
  static const Color sleepColor = Color(0xFF9B59B6);
  static const Color caloriesColor = Color(0xFFF39C12);
  static const Color stressColor = Color(0xFFE67E22);
  static const Color oxygenColor = Color(0xFF1ABC9C);
  
  // Gradient colors
  static const List<Color> heartRateGradient = [
    Color(0xFFE74C3C),
    Color(0xFFC0392B),
  ];
  
  static const List<Color> stepsGradient = [
    Color(0xFF3498DB),
    Color(0xFF2980B9),
  ];
  
  static const List<Color> sleepGradient = [
    Color(0xFF9B59B6),
    Color(0xFF8E44AD),
  ];
  
  // Text colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B8C8);
  static const Color textTertiary = Color(0xFF6B7280);
  
  // UI colors
  static const Color borderColor = Color(0xFF2D3748);
  static const Color dividerColor = Color(0xFF374151);
  static const Color successColor = Color(0xFF10B981);
  static const Color warningColor = Color(0xFFF59E0B);
  static const Color errorColor = Color(0xFFEF4444);
  static const Color infoColor = Color(0xFF3B82F6);
  
  // Chart colors
  static const Color gridLineColor = Color(0xFF2D3748);
  static const Color tooltipBackground = Color(0xFF1F2937);
  
  // Shimmer colors for loading states
  static const Color shimmerBase = Color(0xFF1A2038);
  static const Color shimmerHighlight = Color(0xFF2D3748);
}