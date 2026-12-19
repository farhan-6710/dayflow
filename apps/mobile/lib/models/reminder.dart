import 'package:material_ui/material_ui.dart';

import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/utils/time_text.dart';

/// A daily reminder.
class Reminder {
  const Reminder({
    required this.id,
    required this.title,
    required this.description,
    required this.time,
    required this.days,
    this.isDisabled = false,
    this.disabledUntil,
  });

  factory Reminder.fromJson(Map<String, dynamic> json) {
    final days = json['days_of_week'] as List<dynamic>? ?? const [];
    final until = json['disabled_until'] as String?;
    return Reminder(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      time: json['reminder_time'] as String,
      days: [for (final key in _dayKeys) days.contains(key)],
      isDisabled: json['is_disabled'] as bool? ?? false,
      disabledUntil: until == null ? null : DateTime.parse(until),
    );
  }

  static const _dayKeys = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

  final String id;
  final String title;
  final String description;

  /// When it fires, as display text ("7:00 AM"), like `reminder_time`.
  final String time;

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

  Map<String, dynamic> toJson() {
    final until = disabledUntil;
    return {
      'title': title,
      'description': description.isEmpty ? null : description,
      'reminder_time': time,
      'days_of_week': [
        for (final (index, isOn) in days.indexed)
          if (isOn) _dayKeys[index],
      ],
      'is_disabled': isDisabled,
      'disabled_until': until == null ? null : DateFormatters.isoDate(until),
    };
  }
}
