import 'package:material_ui/material_ui.dart';

/// Times are stored as display text ("7:00 AM"), as on web and in the database.
abstract final class TimeText {
  static final _pattern = RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)$');

  /// "7:00 AM" from a picked time.
  static String format(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${time.period == DayPeriod.am ? 'AM' : 'PM'}';
  }

  /// The time in "7:00 AM", or null when the text isn't a valid time.
  static TimeOfDay? parse(String text) {
    final match = _pattern.firstMatch(text.trim().toUpperCase());
    if (match == null) return null;
    final hour = int.parse(match[1]!);
    final minute = int.parse(match[2]!);
    if (hour < 1 || hour > 12 || minute > 59) return null;
    final isPm = match[3] == 'PM';
    return TimeOfDay(hour: hour % 12 + (isPm ? 12 : 0), minute: minute);
  }

  /// Minutes since midnight, for comparing two times. Invalid text sorts first.
  static int minutesOf(String text) {
    final time = parse(text);
    return time == null ? -1 : time.hour * 60 + time.minute;
  }

  /// "42m", "2h" or "2h 5m" from a number of minutes.
  static String span(int minutes) {
    final (hours, rest) = (minutes ~/ 60, minutes % 60);
    if (hours == 0) return '${rest}m';
    return rest == 0 ? '${hours}h' : '${hours}h ${rest}m';
  }
}
