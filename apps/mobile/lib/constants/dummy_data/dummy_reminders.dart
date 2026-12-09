import 'package:material_ui/material_ui.dart';

import 'package:dayflow/models/reminder.dart';

/// Dummy daily reminders. Day lists run Monday first.
abstract final class DummyReminders {
  static const _everyDay = [true, true, true, true, true, true, true];
  static const _exceptSunday = [true, true, true, true, true, true, false];
  static const _weekdays = [true, true, true, true, true, false, false];

  /// The icon a reminder gets when it is added in the app.
  static const newIcon = Icons.notifications_none_rounded;

  static const all = [
    Reminder(
      id: 'r1',
      title: 'Morning Workout',
      description: "Complete today's training session and log how it felt before starting work.",
      time: '7:00 AM',
      icon: Icons.fitness_center_rounded,
      iconTurns: -0.125,
      days: _exceptSunday,
    ),
    Reminder(
      id: 'r2',
      title: 'Lunch Time',
      description: 'Step away from the desk, eat a proper meal, and take a short walk after.',
      time: '1:12 PM',
      icon: Icons.restaurant_rounded,
      days: _exceptSunday,
    ),
    Reminder(
      id: 'r3',
      title: "Log Today's Harmony Work",
      description: 'Update Harmony with the office work completed today before wrapping up.',
      time: '6:00 PM',
      icon: Icons.laptop_outlined,
      days: _weekdays,
    ),
    Reminder(
      id: 'r4',
      title: 'Dinner Time',
      description:
          'Sit down for dinner and keep it off screens until the meal is done.',
      time: '9:30 PM',
      icon: Icons.dinner_dining_outlined,
      days: _everyDay,
    ),
  ];
}
