import 'dart:collection';
import '../models/biometric_data.dart';
import '../models/metric_type.dart';

/// Simple in-memory cache for biometric data
class DataCache {
  final _cache = HashMap<String, CacheEntry>();
  final Duration _cacheDuration;

  DataCache({Duration cacheDuration = const Duration(minutes: 5)})
      : _cacheDuration = cacheDuration;

  /// Get cached data if available and not expired
  BiometricMetric? get(MetricType type, DateTime startTime, DateTime endTime) {
    final key = _generateKey(type, startTime, endTime);
    final entry = _cache[key];

    if (entry == null) return null;

    if (DateTime.now().difference(entry.timestamp) > _cacheDuration) {
      _cache.remove(key);
      return null;
    }

    return entry.data;
  }

  /// Store data in cache
  void put(MetricType type, DateTime startTime, DateTime endTime, BiometricMetric data) {
    final key = _generateKey(type, startTime, endTime);
    _cache[key] = CacheEntry(
      data: data,
      timestamp: DateTime.now(),
    );
  }

  /// Clear all cached data
  void clear() {
    _cache.clear();
  }

  /// Clear expired entries
  void clearExpired() {
    final now = DateTime.now();
    _cache.removeWhere((key, entry) {
      return now.difference(entry.timestamp) > _cacheDuration;
    });
  }

  String _generateKey(MetricType type, DateTime startTime, DateTime endTime) {
    return '${type.name}_${startTime.millisecondsSinceEpoch}_${endTime.millisecondsSinceEpoch}';
  }
}

class CacheEntry {
  final BiometricMetric data;
  final DateTime timestamp;

  CacheEntry({
    required this.data,
    required this.timestamp,
  });
}