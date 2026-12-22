import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:material_ui/material_ui.dart';

/// A reminder that will alert, with its next time.
typedef NextAlert = ({Reminder reminder, DateTime time});

/// When [reminder] alerts next, or null when it is off or over.
DateTime? nextAlertTime(Reminder reminder, DateTime now) {
  final times = [...reminder.firstAlerts(now)]..sort();
  return times.firstOrNull;
}

/// The reminders that will alert, the first one first.
List<NextAlert> nextAlerts(List<Reminder> reminders, DateTime now) {
  final alerts = <NextAlert>[];
  for (final reminder in reminders) {
    final time = nextAlertTime(reminder, now);
    if (time != null) alerts.add((reminder: reminder, time: time));
  }
  return alerts..sort((a, b) => a.time.compareTo(b.time));
}

/// When a reminder fires next, as card text: "Next: Today, 6:00 PM", or
/// when it is off, "Off until Dec 12, 7:00 AM" (as on web). One that rang once
/// says "Passed: Dec 30, 2026, 11:50 PM".
String nextReminderLabel(Reminder reminder, DateTime now) {
  if (!reminder.isActiveOn(now)) {
    final day = reminder.remindOn;
    if (day != null) {
      return 'Passed: ${DateFormatters.mediumDate(day)}, ${reminder.time}';
    }
    final until = reminder.disabledUntil;
    if (until == null) return 'Off, ${reminder.time}';
    return 'Off until ${DateFormatters.monthDay(until)}, ${reminder.time}';
  }
  if (reminder.firstAlerts(now).isEmpty) return 'No repeat days chosen';
  return 'Next: ${nextReminderTime(reminder, now)}';
}

/// "Today, 6:00 PM", for a reminder that alerts again. From a week ahead on it
/// is a date: "Wed, Dec 30, 11:50 PM".
String nextReminderTime(Reminder reminder, DateTime now) {
  final next = nextAlertTime(reminder, now)!;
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
    for (final alert in nextAlerts(reminders, now)) alert.reminder,
  ];
  return [
    ...coming,
    for (final reminder in reminders)
      if (!coming.contains(reminder)) reminder,
  ];
}
