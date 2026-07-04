extension DateTimeExtensions on DateTime {
  /// Strips time-of-day, useful for grouping/streak/calendar logic where
  /// only the calendar day matters.
  DateTime get dateOnly => DateTime(year, month, day);

  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  bool get isToday => isSameDay(DateTime.now());

  bool get isYesterday =>
      isSameDay(DateTime.now().subtract(const Duration(days: 1)));

  DateTime get startOfWeek =>
      dateOnly.subtract(Duration(days: weekday - DateTime.monday));

  DateTime get endOfWeek => startOfWeek.add(const Duration(days: 6));

  DateTime get startOfMonth => DateTime(year, month, 1);

  DateTime get endOfMonth => DateTime(year, month + 1, 0);

  DateTime get startOfYear => DateTime(year, 1, 1);

  DateTime get endOfYear => DateTime(year, 12, 31);

  /// Number of whole calendar days between this date and [other],
  /// ignoring time-of-day.
  int daysBetween(DateTime other) =>
      dateOnly.difference(other.dateOnly).inDays;
}
