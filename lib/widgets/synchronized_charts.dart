import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../core/theme/colors.dart';
import '../models/biometric_entry.dart';
import '../models/journal_entry.dart';
import '../utils/data_decimator.dart';
import 'package:intl/intl.dart';

/// Synchronized charts widget with shared crosshair and tooltips
class SynchronizedCharts extends StatefulWidget {
  final List<BiometricEntry> data;
  final Map<DateTime, JournalEntry> journals;
  final int maxDataPoints;

  const SynchronizedCharts({
    super.key,
    required this.data,
    required this.journals,
    this.maxDataPoints = 100,
  });

  @override
  State<SynchronizedCharts> createState() => _SynchronizedChartsState();
}

enum ZoomLevel {
  x1,
  x2,
  x4,
}

extension ZoomLevelExtension on ZoomLevel {
  String get label {
    switch (this) {
      case ZoomLevel.x1:
        return '1x';
      case ZoomLevel.x2:
        return '2x';
      case ZoomLevel.x4:
        return '4x';
    }
  }

  double get multiplier {
    switch (this) {
      case ZoomLevel.x1:
        return 1.0;
      case ZoomLevel.x2:
        return 2.0;
      case ZoomLevel.x4:
        return 4.0;
    }
  }
}

class _SynchronizedChartsState extends State<SynchronizedCharts> {
  int? touchedIndex;
  late TransformationController _transformationController;
  ZoomLevel _zoomLevel = ZoomLevel.x1;

  @override
  void initState() {
    super.initState();
    _transformationController = TransformationController();

    // Sync gesture-based zoom with manual zoom level buttons
    _transformationController.addListener(_onTransformationChanged);
  }

  void _onTransformationChanged() {
    // Extract scale from transformation matrix
    final scale = _transformationController.value.getMaxScaleOnAxis();

    // Update zoom level based on current scale
    setState(() {
      if (scale < 1.5) {
        _zoomLevel = ZoomLevel.x1;
      } else if (scale < 3.0) {
        _zoomLevel = ZoomLevel.x2;
      } else {
        _zoomLevel = ZoomLevel.x4;
      }
    });
  }

  @override
  void dispose() {
    _transformationController.removeListener(_onTransformationChanged);
    _transformationController.dispose();
    super.dispose();
  }

  void _showJournalDetails(BuildContext context, JournalEntry journal, DateTime date) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.backgroundSecondary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Journal Entry',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.textSecondary),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              DateFormat('MMMM dd, yyyy').format(date),
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderColor),
              ),
              child: Row(
                children: [
                  Text(
                    journal.moodEmoji,
                    style: const TextStyle(fontSize: 32),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Mood',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${journal.mood}/5',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (journal.note.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Note',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderColor),
                ),
                child: Text(
                  journal.note,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) {
      return const EmptyChartState();
    }

    return Column(
      children: [
        // Zoom controls
        _buildZoomControls(),
        const SizedBox(height: 16),

        // Scrollable charts
        buildChart(
          title: 'HRV (Heart Rate Variability)',
          color: AppColors.heartRateColor,
          getData: (entry) => entry.hrv,
          unit: 'ms',
          showBands: true,
        ),
        const SizedBox(height: 24),
        buildChart(
          title: 'RHR (Resting Heart Rate)',
          color: AppColors.stepsColor,
          getData: (entry) => entry.rhr.toDouble(),
          unit: 'bpm',
        ),
        const SizedBox(height: 24),
        buildChart(
          title: 'Steps',
          color: AppColors.oxygenColor,
          getData: (entry) => entry.steps.toDouble(),
          unit: 'steps',
        ),
      ],
    );
  }

  Widget _buildZoomControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Zoom Level',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderColor),
          ),
          padding: const EdgeInsets.all(4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: ZoomLevel.values.map((level) {
              final isSelected = level == _zoomLevel;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _zoomLevel = level;
                      // Apply zoom to transformation controller
                      _transformationController.value = Matrix4.identity()
                        ..scale(level.multiplier, 1.0, 1.0);
                    });
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryBlue
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      level.label,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.normal,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget buildChart({
    required String title,
    required Color color,
    required double Function(BiometricEntry) getData,
    required String unit,
    bool showBands = false,
  }) {
    // Convert data to FlSpot format
    final spots = widget.data.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), getData(entry.value));
    }).toList();

    // Decimate data if needed for performance
    final decimatedSpots = widget.data.length > widget.maxDataPoints
        ? DataDecimator.decimateLTTB(spots, widget.maxDataPoints)
        : spots;

    // Calculate rolling mean and std dev for HRV bands
    List<FlSpot>? rollingMean;
    List<FlSpot>? rollingStdDev;
    if (showBands && spots.length >= 7) {
      rollingMean = DataDecimator.calculateRollingMean(spots, 7);
      rollingStdDev = DataDecimator.calculateRollingStdDev(spots, rollingMean, 7);
    }

    final minMax = DataDecimator.getMinMax(decimatedSpots);
    final padding = (minMax.max - minMax.min) * 0.1;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (touchedIndex != null && touchedIndex! < widget.data.length)
                Text(
                  '${getData(widget.data[touchedIndex!]).toStringAsFixed(1)} $unit',
                  style: TextStyle(
                    color: color,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                minY: minMax.min - padding,
                maxY: minMax.max + padding,
                lineTouchData: LineTouchData(
                  enabled: true,
                  touchCallback: (event, response) {
                    if (response != null && response.lineBarSpots != null) {
                      final spot = response.lineBarSpots!.first;
                      final index = spot.x.round();
                      setState(() {
                        touchedIndex = index;
                      });

                      // Show journal details on long press
                      if (event is FlLongPressEnd && index >= 0 && index < widget.data.length) {
                        final entry = widget.data[index];
                        final dateOnly = DateTime(entry.date.year, entry.date.month, entry.date.day);
                        final journal = widget.journals[dateOnly];
                        if (journal != null) {
                          _showJournalDetails(context, journal, dateOnly);
                        }
                      }
                    } else if (event is FlPanEndEvent || event is FlTapUpEvent) {
                      setState(() {
                        touchedIndex = null;
                      });
                    }
                  },
                  getTouchedSpotIndicator: (barData, spotIndexes) {
                    return spotIndexes.map((index) {
                      return TouchedSpotIndicatorData(
                        FlLine(
                          color: color.withValues(alpha: 0.5),
                          strokeWidth: 2,
                          dashArray: [5, 5],
                        ),
                        FlDotData(
                          show: true,
                          getDotPainter: (spot, percent, barData, index) {
                            return FlDotCirclePainter(
                              radius: 6,
                              color: color,
                              strokeWidth: 2,
                              strokeColor: Colors.white,
                            );
                          },
                        ),
                      );
                    }).toList();
                  },
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => AppColors.tooltipBackground,
                    tooltipRoundedRadius: 8,
                    tooltipPadding: const EdgeInsets.all(12),
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        final index = spot.x.round();
                        if (index >= 0 && index < widget.data.length) {
                          final entry = widget.data[index];
                          final dateStr = DateFormat('MMM dd').format(entry.date);
                          final dateOnly = DateTime(entry.date.year, entry.date.month, entry.date.day);
                          final journal = widget.journals[dateOnly];

                          String tooltipText = '$dateStr\n${spot.y.toStringAsFixed(1)} $unit';

                          // Add journal info if exists
                          if (journal != null) {
                            tooltipText += '\n\n${journal.moodEmoji} Mood: ${journal.mood}/5';
                            if (journal.note.isNotEmpty) {
                              final shortNote = journal.note.length > 40
                                  ? '${journal.note.substring(0, 40)}...'
                                  : journal.note;
                              tooltipText += '\n"$shortNote"';
                            }
                          }

                          return LineTooltipItem(
                            tooltipText,
                            const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              height: 1.4,
                            ),
                          );
                        }
                        return null;
                      }).toList();
                    },
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: true,
                  horizontalInterval: (minMax.max - minMax.min) / 4,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: AppColors.gridLineColor,
                      strokeWidth: 1,
                    );
                  },
                  getDrawingVerticalLine: (value) {
                    return FlLine(
                      color: AppColors.gridLineColor.withValues(alpha: 0.5),
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 45,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toStringAsFixed(0),
                          style: const TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 11,
                          ),
                        );
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: widget.data.length / 5,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < widget.data.length) {
                          final date = widget.data[index].date;
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              DateFormat('MMM dd').format(date),
                              style: const TextStyle(
                                color: AppColors.textTertiary,
                                fontSize: 10,
                              ),
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  // Main data line
                  LineChartBarData(
                    spots: decimatedSpots,
                    isCurved: true,
                    color: color,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      checkToShowDot: (spot, barData) {
                        // Only show dots for journal entries
                        final dataIndex = spot.x.round();
                        if (dataIndex >= 0 && dataIndex < widget.data.length) {
                          final date = widget.data[dataIndex].date;
                          final dateOnly = DateTime(date.year, date.month, date.day);
                          return widget.journals.containsKey(dateOnly);
                        }
                        return false;
                      },
                      getDotPainter: (spot, percent, barData, index) {
                        // Enhanced visual for journal entries
                        final dataIndex = spot.x.round();
                        if (dataIndex >= 0 && dataIndex < widget.data.length) {
                          final date = widget.data[dataIndex].date;
                          final dateOnly = DateTime(date.year, date.month, date.day);
                          if (widget.journals.containsKey(dateOnly)) {
                            return FlDotCirclePainter(
                              radius: 6,
                              color: AppColors.warningColor,
                              strokeWidth: 3,
                              strokeColor: AppColors.backgroundPrimary,
                            );
                          }
                        }
                        return FlDotCirclePainter(
                          radius: 0,
                          color: Colors.transparent,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          color.withValues(alpha: 0.3),
                          color.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                  // Rolling mean band (upper)
                  if (showBands && rollingMean != null && rollingStdDev != null)
                    LineChartBarData(
                      spots: List.generate(rollingMean.length, (i) {
                        return FlSpot(
                          rollingMean![i].x,
                          rollingMean[i].y + rollingStdDev![i].y,
                        );
                      }),
                      isCurved: true,
                      color: color.withValues(alpha: 0.2),
                      barWidth: 1,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(show: false),
                    ),
                  // Rolling mean band (lower)
                  if (showBands && rollingMean != null && rollingStdDev != null)
                    LineChartBarData(
                      spots: List.generate(rollingMean.length, (i) {
                        return FlSpot(
                          rollingMean![i].x,
                          rollingMean[i].y - rollingStdDev![i].y,
                        );
                      }),
                      isCurved: true,
                      color: color.withValues(alpha: 0.2),
                      barWidth: 1,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(show: false),
                    ),
                ],
                // Vertical lines for journal entries
                extraLinesData: ExtraLinesData(
                  verticalLines: widget.journals.entries.map((entry) {
                    final index = widget.data.indexWhere((d) {
                      final dateOnly = DateTime(d.date.year, d.date.month, d.date.day);
                      return dateOnly == entry.key;
                    });
                    if (index >= 0) {
                      return VerticalLine(
                        x: index.toDouble(),
                        color: AppColors.warningColor.withValues(alpha: 0.3),
                        strokeWidth: 2,
                        dashArray: [5, 5],
                        label: VerticalLineLabel(
                          show: true,
                          alignment: Alignment.topRight,
                          padding: const EdgeInsets.all(4),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                          ),
                          labelResolver: (_) => entry.value.moodEmoji,
                        ),
                      );
                    }
                    return VerticalLine(x: -1);
                  }).where((line) => line.x >= 0).toList(),
                ),
              ),
              transformationConfig: FlTransformationConfig(
                scaleAxis: FlScaleAxis.horizontal,
                minScale: 1.0,
                maxScale: 4.0,
                transformationController: _transformationController,
              ),
            ),
          ),
        ],
      ),
    );
  }

}

/// Empty state widget displayed when no data is available
class EmptyChartState extends StatelessWidget {
  const EmptyChartState({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.insert_chart_outlined,
            size: 64,
            color: AppColors.textTertiary,
          ),
          const SizedBox(height: 16),
          const Text(
            'No Data Available',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Select a different date range to view data',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}