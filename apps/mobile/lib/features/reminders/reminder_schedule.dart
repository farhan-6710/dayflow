import 'package:material_ui/material_ui.dart';

import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/utils/date_formatters.dart';

/// When a reminder fires next, as card text: "Next: Today, 6:00 PM", or
/// when it is off, "Off until Dec 12, 7:00 AM" (as on web).
String nextReminderLabel(Reminder reminder, DateTime now) {
  if (!reminder.isActiveOn(now)) {
    final until = reminder.disabledUntil;
    final when = until == null
        ? ''
        : ' until ${DateFormatters.monthDay(until)}';
    return 'Off$when, ${reminder.time}';
  }
  if (reminder.firstAlerts(now).isEmpty) return 'No repeat days chosen';
  return 'Next: ${nextReminderTime(reminder, now)}';
}

/// "Today, 6:00 PM", for a reminder that alerts again.
String nextReminderTime(Reminder reminder, DateTime now) {
  final next = ([...reminder.firstAlerts(now)]..sort()).first;
  final offset = DateUtils.dateOnly(next)
      .difference(DateUtils.dateOnly(now))
      .inDays;
  final day = switch (offset) {
    0 => 'Today',
    1 => 'Tomorrow',
    // `weekdayNames` starts on Monday, and `weekday` is 1 for Monday.
    _ => DateFormatters.weekdayNames[next.weekday - 1],
  };
  return '$day, ${reminder.time}';
}
