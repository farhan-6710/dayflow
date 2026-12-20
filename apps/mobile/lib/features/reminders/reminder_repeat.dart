import 'package:flutter/foundation.dart';

import 'package:dayflow/models/reminder.dart';

/// How often a reminder rings, as the Repeat field offers it.
enum ReminderRepeat {
  everyDay('Every day'),
  weekdays('Weekdays, Monday to Friday'),
  custom('Custom days'),
  once('Only once, on a date');

  const ReminderRepeat(this.label);

  final String label;

  static const _weekdays = [true, true, true, true, true, false, false];

  /// What [reminder] does now. A new one rings every day.
  static ReminderRepeat of(Reminder? reminder) {
    if (reminder == null) return everyDay;
    if (reminder.remindOn != null) return once;
    if (!reminder.days.contains(false)) return everyDay;
    if (listEquals(reminder.days, _weekdays)) return weekdays;
    return custom;
  }

  /// The days it repeats on, Monday first. [chosen] are the custom ones.
  List<bool> days(List<bool> chosen) => switch (this) {
    everyDay => List.filled(7, true),
    weekdays => _weekdays,
    custom => chosen,
    once => List.filled(7, false),
  };
}
