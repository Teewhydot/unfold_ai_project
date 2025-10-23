import 'package:flutter/material.dart';
import '../core/theme/colors.dart';

enum DateRange {
  week7,
  days30,
  days90,
}

extension DateRangeExtension on DateRange {
  String get label {
    switch (this) {
      case DateRange.week7:
        return '7d';
      case DateRange.days30:
        return '30d';
      case DateRange.days90:
        return '90d';
    }
  }

  int get days {
    switch (this) {
      case DateRange.week7:
        return 7;
      case DateRange.days30:
        return 30;
      case DateRange.days90:
        return 90;
    }
  }
}

class RangeSelector extends StatelessWidget {
  final DateRange selectedRange;
  final ValueChanged<DateRange> onRangeChanged;

  const RangeSelector({
    super.key,
    required this.selectedRange,
    required this.onRangeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: DateRange.values.map((range) {
          final isSelected = range == selectedRange;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: InkWell(
              onTap: () => onRangeChanged(range),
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
                  range.label,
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
    );
  }
}