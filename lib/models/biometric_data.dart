import 'metric_type.dart';

/// Represents a single biometric data point
class BiometricDataPoint {
  final DateTime timestamp;
  final double value;
  final MetricType type;

  BiometricDataPoint({
    required this.timestamp,
    required this.value,
    required this.type,
  });

  factory BiometricDataPoint.fromJson(Map<String, dynamic> json, MetricType type) {
    return BiometricDataPoint(
      timestamp: DateTime.parse(json['timestamp'] as String),
      value: (json['value'] as num).toDouble(),
      type: type,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'value': value,
      'type': type.name,
    };
  }
}

/// Represents aggregated biometric data for a metric
class BiometricMetric {
  final MetricType type;
  final List<BiometricDataPoint> dataPoints;
  final double currentValue;
  final double? averageValue;
  final double? minValue;
  final double? maxValue;
  final DateTime lastUpdated;

  BiometricMetric({
    required this.type,
    required this.dataPoints,
    required this.currentValue,
    this.averageValue,
    this.minValue,
    this.maxValue,
    required this.lastUpdated,
  });

  factory BiometricMetric.fromJson(Map<String, dynamic> json) {
    final type = MetricType.values.firstWhere(
      (e) => e.name == json['type'],
      orElse: () => MetricType.heartRate,
    );

    final dataPointsList = (json['dataPoints'] as List?)
            ?.map((e) => BiometricDataPoint.fromJson(e as Map<String, dynamic>, type))
            .toList() ??
        [];

    return BiometricMetric(
      type: type,
      dataPoints: dataPointsList,
      currentValue: (json['currentValue'] as num).toDouble(),
      averageValue: json['averageValue'] != null ? (json['averageValue'] as num).toDouble() : null,
      minValue: json['minValue'] != null ? (json['minValue'] as num).toDouble() : null,
      maxValue: json['maxValue'] != null ? (json['maxValue'] as num).toDouble() : null,
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'dataPoints': dataPoints.map((e) => e.toJson()).toList(),
      'currentValue': currentValue,
      'averageValue': averageValue,
      'minValue': minValue,
      'maxValue': maxValue,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  /// Calculate statistics from data points
  BiometricMetric withCalculatedStats() {
    if (dataPoints.isEmpty) return this;

    final values = dataPoints.map((e) => e.value).toList();
    final sum = values.reduce((a, b) => a + b);
    final avg = sum / values.length;
    final min = values.reduce((a, b) => a < b ? a : b);
    final max = values.reduce((a, b) => a > b ? a : b);

    return BiometricMetric(
      type: type,
      dataPoints: dataPoints,
      currentValue: currentValue,
      averageValue: avg,
      minValue: min,
      maxValue: max,
      lastUpdated: lastUpdated,
    );
  }
}