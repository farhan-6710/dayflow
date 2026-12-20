import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/dashboard/home_queries.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/utils/date_formatters.dart';

/// When a reminder fires next, as card text: "Next: Today, 6:00 PM", or
/// when it is off, "Off until Dec 12, 7:00 AM" (as on web). One that rang once
/// says "Passed: Dec 30, 2026, 11:50 PM".
String nextReminderLabel(Reminder reminder, DateTime now) {
  if (!reminder.isActiveOn(now)) {
    if (reminder.remindOn case final day?) {
      return 'Passed: ${DateFormatters.mediumDate(day)}, ${reminder.time}';
    }
    final until = reminder.disabledUntil;
    final when = until == null
        ? ''
        : ' until ${DateFormatters.monthDay(until)}';
    return 'Off$when, ${reminder.time}';
  }
  if (reminder.firstAlerts(now).isEmpty) return 'No repeat days chosen';
  return 'Next: ${nextReminderTime(reminder, now)}';
}

/// "Today, 6:00 PM", for a reminder that alerts again. From a week ahead on it
/// is a date: "Wed, Dec 30, 11:50 PM".
String nextReminderTime(Reminder reminder, DateTime now) {
  final next = ([...reminder.firstAlerts(now)]..sort()).first;
  final offset = DateUtils.dateOnly(next)
      .difference(DateUtils.dateOnly(now))
      .inDays;
  final day = switch (offset) {
    0 => 'Today',
    1 => 'Tomorrow',
    >= 7 when next.year != now.year => DateFormatters.mediumDate(next),
    >= 7 => DateFormatters.weekdayMonthDay(next),
    // `weekdayNames` starts on Monday, and `weekday` is 1 for Monday.
    _ => DateFormatters.weekdayNames[next.weekday - 1],
  };
  return '$day, ${reminder.time}';
}

/// What rings next comes first. The ones that are off or over come last.
List<Reminder> sortedByNext(List<Reminder> reminders, DateTime now) {
  final coming = [
    for (final (reminder, _) in nextAlerts(reminders, now)) reminder,
  ];
  return [
    ...coming,
    for (final reminder in reminders)
      if (!coming.contains(reminder)) reminder,
  ];
}
