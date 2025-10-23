import 'package:flutter/material.dart';
import '../core/theme/colors.dart';

/// Enum representing different types of biometric metrics
enum MetricType {
  heartRate,
  steps,
  sleep,
  calories,
  stress,
  oxygen,
}

extension MetricTypeExtension on MetricType {
  String get displayName {
    switch (this) {
      case MetricType.heartRate:
        return 'Heart Rate';
      case MetricType.steps:
        return 'Steps';
      case MetricType.sleep:
        return 'Sleep';
      case MetricType.calories:
        return 'Calories';
      case MetricType.stress:
        return 'Stress Level';
      case MetricType.oxygen:
        return 'Blood Oxygen';
    }
  }

  String get unit {
    switch (this) {
      case MetricType.heartRate:
        return 'bpm';
      case MetricType.steps:
        return 'steps';
      case MetricType.sleep:
        return 'hrs';
      case MetricType.calories:
        return 'kcal';
      case MetricType.stress:
        return '/10';
      case MetricType.oxygen:
        return '%';
    }
  }

  Color get color {
    switch (this) {
      case MetricType.heartRate:
        return AppColors.heartRateColor;
      case MetricType.steps:
        return AppColors.stepsColor;
      case MetricType.sleep:
        return AppColors.sleepColor;
      case MetricType.calories:
        return AppColors.caloriesColor;
      case MetricType.stress:
        return AppColors.stressColor;
      case MetricType.oxygen:
        return AppColors.oxygenColor;
    }
  }

  IconData get icon {
    switch (this) {
      case MetricType.heartRate:
        return Icons.favorite;
      case MetricType.steps:
        return Icons.directions_walk;
      case MetricType.sleep:
        return Icons.bedtime;
      case MetricType.calories:
        return Icons.local_fire_department;
      case MetricType.stress:
        return Icons.psychology;
      case MetricType.oxygen:
        return Icons.air;
    }
  }
}