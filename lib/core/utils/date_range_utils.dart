enum DateRangePreset {
  today,
  yesterday,
  last7Days,
  last30Days,
  currentMonth,
  previousMonth,
  custom,
}

class DateRangeUtils {
  /// Get date range for preset
  static DateTimeRange getDateRange(
    DateRangePreset preset, {
    DateTime? customStart,
    DateTime? customEnd,
  }) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    switch (preset) {
      case DateRangePreset.today:
        return DateTimeRange(
          start: today,
          end: today
              .add(const Duration(days: 1))
              .subtract(const Duration(seconds: 1)),
        );

      case DateRangePreset.yesterday:
        final yesterday = today.subtract(const Duration(days: 1));
        return DateTimeRange(
          start: yesterday,
          end: yesterday
              .add(const Duration(days: 1))
              .subtract(const Duration(seconds: 1)),
        );

      case DateRangePreset.last7Days:
        return DateTimeRange(
          start: today.subtract(const Duration(days: 6)),
          end: today
              .add(const Duration(days: 1))
              .subtract(const Duration(seconds: 1)),
        );

      case DateRangePreset.last30Days:
        return DateTimeRange(
          start: today.subtract(const Duration(days: 29)),
          end: today
              .add(const Duration(days: 1))
              .subtract(const Duration(seconds: 1)),
        );

      case DateRangePreset.currentMonth:
        final firstDayOfMonth = DateTime(now.year, now.month, 1);
        final lastDayOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
        return DateTimeRange(start: firstDayOfMonth, end: lastDayOfMonth);

      case DateRangePreset.previousMonth:
        final firstDayOfPrevMonth = DateTime(now.year, now.month - 1, 1);
        final lastDayOfPrevMonth = DateTime(now.year, now.month, 0, 23, 59, 59);
        return DateTimeRange(
          start: firstDayOfPrevMonth,
          end: lastDayOfPrevMonth,
        );

      case DateRangePreset.custom:
        if (customStart == null || customEnd == null) {
          throw ArgumentError('Custom date range requires start and end dates');
        }
        return DateTimeRange(start: customStart, end: customEnd);
    }
  }

  /// Get display label for preset
  static String getLabel(DateRangePreset preset) {
    switch (preset) {
      case DateRangePreset.today:
        return 'اليوم';
      case DateRangePreset.yesterday:
        return 'أمس';
      case DateRangePreset.last7Days:
        return 'آخر 7 أيام';
      case DateRangePreset.last30Days:
        return 'آخر 30 يوم';
      case DateRangePreset.currentMonth:
        return 'الشهر الحالي';
      case DateRangePreset.previousMonth:
        return 'الشهر السابق';
      case DateRangePreset.custom:
        return 'نطاق مخصص';
    }
  }

  /// Format date range for display
  static String formatDateRange(DateTime start, DateTime end) {
    final startStr =
        '${start.year}-${start.month.toString().padLeft(2, '0')}-${start.day.toString().padLeft(2, '0')}';
    final endStr =
        '${end.year}-${end.month.toString().padLeft(2, '0')}-${end.day.toString().padLeft(2, '0')}';

    if (startStr == endStr) {
      return startStr;
    }

    return '$startStr إلى $endStr';
  }
}

class DateTimeRange {
  final DateTime start;
  final DateTime end;

  DateTimeRange({required this.start, required this.end});
}
