import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import '../models/biometric_entry.dart';
import '../models/journal_entry.dart';

/// Service for loading biometric and journal data with simulated latency and failures
class DataService {
  static final DataService _instance = DataService._internal();
  factory DataService() => _instance;
  DataService._internal();

  final Random _random = Random();
  List<BiometricEntry>? _cachedBiometrics;
  List<JournalEntry>? _cachedJournals;

  /// Load biometric data with simulated latency (700-1200ms) and 10% failure rate
  Future<List<BiometricEntry>> loadBiometricData() async {
    // Return cached data if available
    if (_cachedBiometrics != null) {
      return _cachedBiometrics!;
    }

    // Simulate network latency (700-1200ms)
    final latency = 700 + _random.nextInt(501);
    await Future.delayed(Duration(milliseconds: latency));

    // Simulate 10% failure rate
    if (_random.nextDouble() < 0.1) {
      throw DataLoadException('Failed to load biometric data. Please try again.');
    }

    try {
      final jsonString = await rootBundle.loadString('assets/biometrics_90d.json');
      final List<dynamic> jsonData = json.decode(jsonString);
      
      _cachedBiometrics = jsonData
          .map((item) => BiometricEntry.fromJson(item as Map<String, dynamic>))
          .toList();
      
      return _cachedBiometrics!;
    } catch (e) {
      if (e is DataLoadException) rethrow;
      throw DataLoadException('Error parsing biometric data: $e');
    }
  }

  /// Load journal data with simulated latency and failures
  Future<List<JournalEntry>> loadJournalData() async {
    // Return cached data if available
    if (_cachedJournals != null) {
      return _cachedJournals!;
    }

    // Simulate network latency (700-1200ms)
    final latency = 700 + _random.nextInt(501);
    await Future.delayed(Duration(milliseconds: latency));

    // Simulate 10% failure rate
    if (_random.nextDouble() < 0.1) {
      throw DataLoadException('Failed to load journal data. Please try again.');
    }

    try {
      final jsonString = await rootBundle.loadString('assets/journals.json');
      final List<dynamic> jsonData = json.decode(jsonString);
      
      _cachedJournals = jsonData
          .map((item) => JournalEntry.fromJson(item as Map<String, dynamic>))
          .toList();
      
      return _cachedJournals!;
    } catch (e) {
      if (e is DataLoadException) rethrow;
      throw DataLoadException('Error parsing journal data: $e');
    }
  }

  /// Load all data concurrently
  Future<({List<BiometricEntry> biometrics, List<JournalEntry> journals})> loadAllData() async {
    final results = await Future.wait([
      loadBiometricData(),
      loadJournalData(),
    ]);

    return (
      biometrics: results[0] as List<BiometricEntry>,
      journals: results[1] as List<JournalEntry>,
    );
  }

  /// Clear cached data
  void clearCache() {
    _cachedBiometrics = null;
    _cachedJournals = null;
  }

  /// Filter biometric data by date range
  List<BiometricEntry> filterByDateRange(
    List<BiometricEntry> data,
    DateTime startDate,
    DateTime endDate,
  ) {
    return data.where((entry) {
      return entry.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
          entry.date.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  /// Get journal entries for specific dates
  Map<DateTime, JournalEntry> getJournalMap(List<JournalEntry> journals) {
    final map = <DateTime, JournalEntry>{};
    for (final journal in journals) {
      final dateOnly = DateTime(journal.date.year, journal.date.month, journal.date.day);
      map[dateOnly] = journal;
    }
    return map;
  }
}

/// Exception thrown when data loading fails
class DataLoadException implements Exception {
  final String message;
  DataLoadException(this.message);

  @override
  String toString() => message;
}