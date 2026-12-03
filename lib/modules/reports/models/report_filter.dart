enum ReportPeriod { today, yesterday, thisWeek, thisMonth, lastMonth, thisYear, custom }

class ReportFilter {
  const ReportFilter({required this.period, this.start, this.end});
  final ReportPeriod period;
  final DateTime? start;
  final DateTime? end;

  DateTimeRangeBounds bounds([DateTime? now]) {
    final today = now ?? DateTime.now();
    final day = DateTime(today.year, today.month, today.day);
    switch (period) {
      case ReportPeriod.today: return DateTimeRangeBounds(day, day.add(const Duration(days: 1)));
      case ReportPeriod.yesterday: return DateTimeRangeBounds(day.subtract(const Duration(days: 1)), day);
      case ReportPeriod.thisWeek:
        final start = day.subtract(Duration(days: day.weekday - 1));
        return DateTimeRangeBounds(start, start.add(const Duration(days: 7)));
      case ReportPeriod.thisMonth:
        final start = DateTime(day.year, day.month);
        return DateTimeRangeBounds(start, DateTime(day.year, day.month + 1));
      case ReportPeriod.lastMonth:
        final start = DateTime(day.year, day.month - 1);
        return DateTimeRangeBounds(start, DateTime(day.year, day.month));
      case ReportPeriod.thisYear:
        return DateTimeRangeBounds(DateTime(day.year), DateTime(day.year + 1));
      case ReportPeriod.custom:
        final a = start ?? day;
        final b = end ?? day;
        return DateTimeRangeBounds(DateTime(a.year, a.month, a.day), DateTime(b.year, b.month, b.day).add(const Duration(days: 1)));
    }
  }
}

class DateTimeRangeBounds {
  const DateTimeRangeBounds(this.start, this.endExclusive);
  final DateTime start;
  final DateTime endExclusive;
  bool contains(DateTime value) => !value.isBefore(start) && value.isBefore(endExclusive);
}
