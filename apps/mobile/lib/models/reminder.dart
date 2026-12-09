import 'package:material_ui/material_ui.dart';

import 'package:dayflow/models/has_id.dart';
import 'package:dayflow/utils/time_text.dart';

/// A daily reminder card: one row of the `reminders` table.
class Reminder implements HasId {
  const Reminder({
    required this.id,
    required this.title,
    required this.description,
    required this.time,
    required this.days,
    this.icon = defaultIcon,
    this.iconTurns = 0,
    this.isDisabled = false,
    this.disabledUntil,
  });

  /// The icon of every reminder that isn't sample data (the table has none).
  static const defaultIcon = Icons.notifications_none_rounded;

  @override
  final String id;
  final String title;
  final String description;

  /// When it fires, as display text ("7:00 AM"), like `reminder_time`.
  final String time;
  final IconData icon;

  /// Rotates the icon: the Material dumbbell is diagonal, and the reference's is level.
  final double iconTurns;

  /// Which days repeat, Monday first (seven values).
  final List<bool> days;

  /// Turned off: for good, or until the end of [disabledUntil], as on web.
  final bool isDisabled;
  final DateTime? disabledUntil;

  /// Whether it alerts on [today]'s date.
  bool isActiveOn(DateTime today) {
    if (!isDisabled) return true;
    final until = disabledUntil;
    return until != null && DateUtils.dateOnly(today).isAfter(until);
  }

  /// The first time of each alert to schedule, from [now] on: one per chosen
  /// weekday (each then repeats weekly), or one when every day is chosen
  /// (it then repeats daily). Empty when it is off for good or has no time.
  List<DateTime> firstAlerts(DateTime now) {
    final at = TimeText.parse(time);
    if (at == null || (isDisabled && disabledUntil == null)) return const [];
    final until = disabledUntil;
    final resume = isDisabled && until != null
        ? DateUtils.addDaysToDate(until, 1)
        : now;
    final from = resume.isAfter(now) ? resume : now;
    final everyDay = !days.contains(false);
    final alerts = <DateTime>[];
    for (var offset = 0; offset < 8; offset++) {
      final day = DateUtils.addDaysToDate(DateUtils.dateOnly(from), offset);
      final fire = DateTime(day.year, day.month, day.day, at.hour, at.minute);
      final weekday = day.weekday - 1; // `days` starts on Monday.
      final isNew = alerts.every((a) => a.weekday != fire.weekday);
      if (!fire.isAfter(from) || !days[weekday] || !isNew) continue;
      alerts.add(fire);
      if (everyDay) break;
    }
    return alerts;
  }

  /// Everything its alerts depend on, so an unchanged reminder is not
  /// scheduled again (ReminderAlerts).
  String get alertPlan =>
      [id, title, description, time, days, isDisabled, disabledUntil].join('|');
}
