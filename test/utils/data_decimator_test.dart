import 'package:flutter_test/flutter_test.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:unfold_ai_project/utils/data_decimator.dart';

void main() {
  group('DataDecimator LTTB Tests', () {
    test('decimateLTTB preserves min and max values', () {
      // Create test data with known min and max
      final data = List.generate(
        100,
        (i) => FlSpot(i.toDouble(), (i * 2).toDouble()),
      );
      
      // Add specific min and max points
      data[25] = const FlSpot(25, 5); // Min
      data[75] = const FlSpot(75, 250); // Max

      final decimated = DataDecimator.decimateLTTB(data, 20);

      // Get min/max from original and decimated
      final originalMinMax = DataDecimator.getMinMax(data);
      final decimatedMinMax = DataDecimator.getMinMax(decimated);

      // Verify min and max are preserved
      expect(decimatedMinMax.min, equals(originalMinMax.min));
      expect(decimatedMinMax.max, equals(originalMinMax.max));
    });

    test('decimateLTTB produces correct output size', () {
      final data = List.generate(
        1000,
        (i) => FlSpot(i.toDouble(), i.toDouble()),
      );

      final threshold = 50;
      final decimated = DataDecimator.decimateLTTB(data, threshold);

      // Output size should match threshold
      expect(decimated.length, equals(threshold));
    });

    test('decimateLTTB handles small datasets', () {
      final data = [
        const FlSpot(0, 0),
        const FlSpot(1, 10),
        const FlSpot(2, 5),
      ];

      final decimated = DataDecimator.decimateLTTB(data, 10);

      // Should return original data if smaller than threshold
      expect(decimated.length, equals(data.length));
    });

    test('decimateLTTB preserves first and last points', () {
      final data = List.generate(
        100,
        (i) => FlSpot(i.toDouble(), i.toDouble()),
      );

      final decimated = DataDecimator.decimateLTTB(data, 20);

      // First and last points must be preserved
      expect(decimated.first.x, equals(data.first.x));
      expect(decimated.first.y, equals(data.first.y));
      expect(decimated.last.x, equals(data.last.x));
      expect(decimated.last.y, equals(data.last.y));
    });
  });

  group('DataDecimator Bucket Average Tests', () {
    test('decimateBucketAverage produces correct output size', () {
      final data = List.generate(
        1000,
        (i) => FlSpot(i.toDouble(), i.toDouble()),
      );

      final threshold = 50;
      final decimated = DataDecimator.decimateBucketAverage(data, threshold);

      expect(decimated.length, equals(threshold));
    });

    test('decimateBucketAverage calculates correct averages', () {
      final data = [
        const FlSpot(0, 10),
        const FlSpot(1, 20),
        const FlSpot(2, 30),
        const FlSpot(3, 40),
      ];

      final decimated = DataDecimator.decimateBucketAverage(data, 2);

      // First bucket average: (10 + 20) / 2 = 15
      // Second bucket average: (30 + 40) / 2 = 35
      expect(decimated.length, equals(2));
      expect(decimated[0].y, equals(15.0));
      expect(decimated[1].y, equals(35.0));
    });
  });

  group('DataDecimator Min/Max Tests', () {
    test('getMinMax returns correct values', () {
      final data = [
        const FlSpot(0, 50),
        const FlSpot(1, 10),
        const FlSpot(2, 100),
        const FlSpot(3, 30),
      ];

      final minMax = DataDecimator.getMinMax(data);

      expect(minMax.min, equals(10.0));
      expect(minMax.max, equals(100.0));
    });

    test('getMinMax handles empty data', () {
      final data = <FlSpot>[];
      final minMax = DataDecimator.getMinMax(data);

      expect(minMax.min, equals(0.0));
      expect(minMax.max, equals(0.0));
    });
  });

  group('DataDecimator Rolling Statistics Tests', () {
    test('calculateRollingMean produces correct length', () {
      final data = List.generate(
        50,
        (i) => FlSpot(i.toDouble(), i.toDouble()),
      );

      final rollingMean = DataDecimator.calculateRollingMean(data, 7);

      expect(rollingMean.length, equals(data.length));
    });

    test('calculateRollingMean computes correct values', () {
      final data = [
        const FlSpot(0, 10),
        const FlSpot(1, 20),
        const FlSpot(2, 30),
        const FlSpot(3, 40),
        const FlSpot(4, 50),
      ];

      final rollingMean = DataDecimator.calculateRollingMean(data, 3);

      // Middle value should be average of surrounding values
      expect(rollingMean[2].y, equals(30.0));
    });

    test('calculateRollingStdDev produces correct length', () {
      final data = List.generate(
        50,
        (i) => FlSpot(i.toDouble(), i.toDouble()),
      );

      final mean = DataDecimator.calculateRollingMean(data, 7);
      final stdDev = DataDecimator.calculateRollingStdDev(data, mean, 7);

      expect(stdDev.length, equals(data.length));
    });

    test('calculateRollingStdDev handles mismatched lengths', () {
      final data = List.generate(
        50,
        (i) => FlSpot(i.toDouble(), i.toDouble()),
      );
      final mean = List.generate(
        40,
        (i) => FlSpot(i.toDouble(), i.toDouble()),
      );

      final stdDev = DataDecimator.calculateRollingStdDev(data, mean, 7);

      expect(stdDev.isEmpty, isTrue);
    });
  });

  group('Performance Tests', () {
    test('decimateLTTB handles large datasets efficiently', () {
      final data = List.generate(
        10000,
        (i) => FlSpot(i.toDouble(), i.toDouble()),
      );

      final stopwatch = Stopwatch()..start();
      final decimated = DataDecimator.decimateLTTB(data, 200);
      stopwatch.stop();

      // Should complete in reasonable time (< 100ms)
      expect(stopwatch.elapsedMilliseconds, lessThan(100));
      expect(decimated.length, equals(200));
    });
  });
}