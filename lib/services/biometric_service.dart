import 'dart:async';
import 'dart:math';
import '../models/biometric_data.dart';
import '../models/metric_type.dart';
import 'data_cache.dart';

/// Service for fetching biometric data
class BiometricService {
  final DataCache _cache = DataCache();
  final Random _random = Random();
  
  // Simulate network latency
  final Duration _networkLatency = const Duration(milliseconds: 500);
  
  // Simulate failure rate (10% chance of failure)
  final double _failureRate = 0.1;

  /// Fetch biometric data for a specific metric and time range
  Future<BiometricMetric> fetchMetricData(
    MetricType type,
    DateTime startTime,
    DateTime endTime,
  ) async {
    // Check cache first
    final cachedData = _cache.get(type, startTime, endTime);
    if (cachedData != null) {
      return cachedData;
    }

    // Simulate network latency
    await Future.delayed(_networkLatency);

    // Simulate random failures
    if (_random.nextDouble() < _failureRate) {
      throw BiometricServiceException('Failed to fetch data. Please try again.');
    }

    // Generate mock data
    final data = _generateMockData(type, startTime, endTime);
    
    // Cache the result
    _cache.put(type, startTime, endTime, data);
    
    return data;
  }

  /// Fetch data for all metrics
  Future<Map<MetricType, BiometricMetric>> fetchAllMetrics(
    DateTime startTime,
    DateTime endTime,
  ) async {
    final results = <MetricType, BiometricMetric>{};
    
    for (final type in MetricType.values) {
      try {
        results[type] = await fetchMetricData(type, startTime, endTime);
      } catch (e) {
        // Continue fetching other metrics even if one fails
        rethrow;
      }
    }
    
    return results;
  }

  /// Generate mock biometric data
  BiometricMetric _generateMockData(
    MetricType type,
    DateTime startTime,
    DateTime endTime,
  ) {
    final duration = endTime.difference(startTime);
    final dataPoints = <BiometricDataPoint>[];
    
    // Generate data points every hour
    final pointCount = (duration.inHours).clamp(24, 168); // Max 1 week of hourly data
    final interval = duration.inMilliseconds ~/ pointCount;
    
    for (int i = 0; i < pointCount; i++) {
      final timestamp = startTime.add(Duration(milliseconds: interval * i));
      final value = _generateValueForType(type, i, pointCount);
      
      dataPoints.add(BiometricDataPoint(
        timestamp: timestamp,
        value: value,
        type: type,
      ));
    }
    
    final currentValue = dataPoints.isNotEmpty ? dataPoints.last.value : 0.0;
    
    return BiometricMetric(
      type: type,
      dataPoints: dataPoints,
      currentValue: currentValue,
      lastUpdated: DateTime.now(),
    ).withCalculatedStats();
  }

  /// Generate realistic values for different metric types
  double _generateValueForType(MetricType type, int index, int total) {
    final timeOfDay = (index % 24) / 24.0; // 0.0 to 1.0 representing time of day
    final noise = (_random.nextDouble() - 0.5) * 0.2; // Random noise
    
    switch (type) {
      case MetricType.heartRate:
        // Heart rate varies throughout the day
        final base = 70.0;
        final variation = 15.0 * sin(timeOfDay * 2 * pi);
        return (base + variation + noise * 10).clamp(50, 120);
        
      case MetricType.steps:
        // More steps during day, less at night
        final dayActivity = timeOfDay > 0.25 && timeOfDay < 0.85 ? 1.0 : 0.1;
        return (_random.nextDouble() * 1000 * dayActivity).clamp(0, 2000);
        
      case MetricType.sleep:
        // Sleep quality varies
        return (7.0 + _random.nextDouble() * 2 + noise).clamp(4, 10);
        
      case MetricType.calories:
        // Calories burned throughout the day
        final base = 50.0;
        final activity = timeOfDay > 0.25 && timeOfDay < 0.85 ? 100.0 : 20.0;
        return (base + _random.nextDouble() * activity).clamp(20, 200);
        
      case MetricType.stress:
        // Stress levels vary
        final base = 4.0;
        final variation = 2.0 * sin(timeOfDay * 2 * pi);
        return (base + variation + noise * 2).clamp(1, 10);
        
      case MetricType.oxygen:
        // Blood oxygen is relatively stable
        return (97.0 + _random.nextDouble() * 2 + noise).clamp(95, 100);
    }
  }

  /// Clear all cached data
  void clearCache() {
    _cache.clear();
  }
}

/// Exception thrown by BiometricService
class BiometricServiceException implements Exception {
  final String message;
  
  BiometricServiceException(this.message);
  
  @override
  String toString() => message;
}