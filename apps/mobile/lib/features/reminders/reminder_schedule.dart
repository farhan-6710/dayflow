import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/utils/time_text.dart';

/// When a reminder fires next, as card text: "Next: Today, 6:00 PM".
/// Looks up to a week ahead for the first repeat day whose time is still to come.
String nextReminderLabel(Reminder reminder, DateTime now) {
  final minutes = TimeText.minutesOf(reminder.time);
  final nowMinutes = now.hour * 60 + now.minute;
  for (var offset = 0; offset <= 7; offset++) {
    // `weekday` is 1 for Monday, and `days` starts on Monday.
    final weekdayIndex = (now.weekday - 1 + offset) % 7;
    final laterToday = offset > 0 || minutes > nowMinutes;
    if (!reminder.days[weekdayIndex] || !laterToday) continue;
    final day = switch (offset) {
      0 => 'Today',
      1 => 'Tomorrow',
      _ => DateFormatters.weekdayNames[weekdayIndex],
    };
    return 'Next: $day, ${reminder.time}';
  }
  return 'No repeat days chosen';
}
