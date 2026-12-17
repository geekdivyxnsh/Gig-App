import 'package:intl/intl.dart';

extension DateX on DateTime {
  DateTime get dateOnly => DateTime(year, month, day);

  /// Whole calendar days from [other] to this date (DST-safe).
  int calendarDaysFrom(DateTime other) {
    final a = DateTime.utc(year, month, day);
    final b = DateTime.utc(other.year, other.month, other.day);
    return a.difference(b).inDays;
  }
}

abstract final class DateFormats {
  /// "Today, 5:30 PM", "Tomorrow, 9:00 AM", "Fri, 20 Dec, 6:00 PM".
  static String friendly(DateTime date, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final days = date.calendarDaysFrom(reference);
    final time = DateFormat.jm().format(date);

    if (days == 0) return 'Today, $time';
    if (days == 1) return 'Tomorrow, $time';
    if (days == -1) return 'Yesterday, $time';
    if (date.year != reference.year) {
      return '${DateFormat('d MMM yyyy').format(date)}, $time';
    }
    return '${DateFormat('EEE, d MMM').format(date)}, $time';
  }

  /// "Wednesday, 16 December"
  static String longDay(DateTime date) =>
      DateFormat('EEEE, d MMMM').format(date);
}
