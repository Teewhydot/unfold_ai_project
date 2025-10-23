import 'dart:math';
import 'package:fl_chart/fl_chart.dart';

/// Data decimation utility using Largest Triangle Three Buckets (LTTB) algorithm
class DataDecimator {
  /// Decimate data points using LTTB algorithm
  /// Preserves visual characteristics while reducing point count
  static List<FlSpot> decimateLTTB(List<FlSpot> data, int threshold) {
    if (data.length <= threshold || threshold <= 2) {
      return List.from(data);
    }

    final decimated = <FlSpot>[];
    
    // Always include first point
    decimated.add(data.first);

    // Bucket size
    final bucketSize = (data.length - 2) / (threshold - 2);

    int a = 0; // Initially a is the first point in the triangle

    for (int i = 0; i < threshold - 2; i++) {
      // Calculate point average for next bucket
      double avgX = 0;
      double avgY = 0;
      int avgRangeStart = ((i + 1) * bucketSize).floor() + 1;
      int avgRangeEnd = ((i + 2) * bucketSize).floor() + 1;
      avgRangeEnd = min(avgRangeEnd, data.length);

      final avgRangeLength = avgRangeEnd - avgRangeStart;

      for (; avgRangeStart < avgRangeEnd; avgRangeStart++) {
        avgX += data[avgRangeStart].x;
        avgY += data[avgRangeStart].y;
      }
      avgX /= avgRangeLength;
      avgY /= avgRangeLength;

      // Get the range for this bucket
      int rangeOffs = ((i + 0) * bucketSize).floor() + 1;
      int rangeTo = ((i + 1) * bucketSize).floor() + 1;

      // Point a
      final pointAX = data[a].x;
      final pointAY = data[a].y;

      double maxArea = -1;
      int maxAreaPoint = rangeOffs;

      for (; rangeOffs < rangeTo; rangeOffs++) {
        // Calculate triangle area over three buckets
        final area = ((pointAX - avgX) * (data[rangeOffs].y - pointAY) -
                (pointAX - data[rangeOffs].x) * (avgY - pointAY))
            .abs() *
            0.5;

        if (area > maxArea) {
          maxArea = area;
          maxAreaPoint = rangeOffs;
        }
      }

      decimated.add(data[maxAreaPoint]);
      a = maxAreaPoint; // This point is the next a
    }

    // Always include last point
    decimated.add(data.last);

    return decimated;
  }

  /// Simple bucket averaging decimation
  static List<FlSpot> decimateBucketAverage(List<FlSpot> data, int threshold) {
    if (data.length <= threshold) {
      return List.from(data);
    }

    final decimated = <FlSpot>[];
    final bucketSize = data.length / threshold;

    for (int i = 0; i < threshold; i++) {
      final start = (i * bucketSize).floor();
      final end = min(((i + 1) * bucketSize).floor(), data.length);
      
      double sumX = 0;
      double sumY = 0;
      int count = 0;

      for (int j = start; j < end; j++) {
        sumX += data[j].x;
        sumY += data[j].y;
        count++;
      }

      if (count > 0) {
        decimated.add(FlSpot(sumX / count, sumY / count));
      }
    }

    return decimated;
  }

  /// Calculate min and max from data points
  static ({double min, double max}) getMinMax(List<FlSpot> data) {
    if (data.isEmpty) {
      return (min: 0.0, max: 0.0);
    }

    double min = data.first.y;
    double max = data.first.y;

    for (final point in data) {
      if (point.y < min) min = point.y;
      if (point.y > max) max = point.y;
    }

    return (min: min, max: max);
  }

  /// Calculate rolling mean
  static List<FlSpot> calculateRollingMean(List<FlSpot> data, int window) {
    if (data.length < window) {
      return List.from(data);
    }

    final result = <FlSpot>[];
    
    for (int i = 0; i < data.length; i++) {
      final start = max(0, i - window ~/ 2);
      final end = min(data.length, i + window ~/ 2 + 1);
      
      double sum = 0;
      int count = 0;
      
      for (int j = start; j < end; j++) {
        sum += data[j].y;
        count++;
      }
      
      result.add(FlSpot(data[i].x, sum / count));
    }
    
    return result;
  }

  /// Calculate standard deviation for rolling window
  static List<FlSpot> calculateRollingStdDev(
    List<FlSpot> data,
    List<FlSpot> mean,
    int window,
  ) {
    if (data.length < window || data.length != mean.length) {
      return [];
    }

    final result = <FlSpot>[];
    
    for (int i = 0; i < data.length; i++) {
      final start = max(0, i - window ~/ 2);
      final end = min(data.length, i + window ~/ 2 + 1);
      
      double sumSquaredDiff = 0;
      int count = 0;
      
      for (int j = start; j < end; j++) {
        final diff = data[j].y - mean[i].y;
        sumSquaredDiff += diff * diff;
        count++;
      }
      
      final stdDev = sqrt(sumSquaredDiff / count);
      result.add(FlSpot(data[i].x, stdDev));
    }
    
    return result;
  }
}