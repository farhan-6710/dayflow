import 'dart:math';

import 'package:dayflow/models/task.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/utils/time_text.dart';

/// Dummy calendar tasks, built around today like the web's
/// `seed:present-month-tasks` script: three past months, this month and next.
/// A fixed random seed gives the same tasks on every run.
abstract final class DummyTasks {
  static const _titles = [
    'Send invoice to Eat Rite',
    'Review Saptagiri homepage',
    'Call Mantoor sales team',
    'Reply to client emails',
    'Plan tomorrow',
    'Update Harmony timesheet',
    'Fix Nick Roofing contact form',
    'Write project notes',
    'Clean the kitchen',
    'Stretch a bit',
    'Read for a while',
    'Prepare work clothes',
    'Back up laptop',
    'Check Yash Computers order',
    'Go for a walk',
    'Pay electricity bill',
  ];

  static const _times = [
    '8:00 AM',
    '9:30 AM',
    '11:00 AM',
    '12:30 PM',
    '2:00 PM',
    '4:00 PM',
    '6:30 PM',
    '8:00 PM',
    '9:30 PM',
  ];

  /// About 88% of past tasks are done; the rest are missed or in progress.
  static const _doneShare = 0.88;

  /// Every dummy task from the first day three months back to the end of next month.
  static List<Task> build(DateTime now) {
    final random = Random(42);
    final today = DateFormatters.dayOf(now);
    final first = DateTime(now.year, now.month - 3);
    final last = DateTime(now.year, now.month + 2, 0);
    final tasks = <Task>[];
    for (var day = first; !day.isAfter(last); day = _nextDay(day)) {
      final isWeekend = day.weekday >= DateTime.saturday;
      final count = isWeekend ? 2 + random.nextInt(3) : 3 + random.nextInt(4);
      final times = ([..._times]..shuffle(random)).take(count).toList()
        ..sort((a, b) => TimeText.minutesOf(a) - TimeText.minutesOf(b));
      for (final start in times) {
        tasks.add(
          Task(
            id: 't${tasks.length + 1}',
            title: _titles[random.nextInt(_titles.length)],
            date: day,
            start: start,
            end: _hourAfter(start),
            status: _statusFor(day, start, today, now, random),
          ),
        );
      }
    }
    return tasks;
  }

  static DateTime _nextDay(DateTime day) =>
      DateTime(day.year, day.month, day.day + 1);

  static String _hourAfter(String start) {
    final time = TimeText.parse(start)!;
    return TimeText.format(time.replacing(hour: (time.hour + 1) % 24));
  }

  static TaskStatus _statusFor(
    DateTime day,
    String start,
    DateTime today,
    DateTime now,
    Random random,
  ) {
    if (day.isAfter(today)) return TaskStatus.todo;
    if (day == today) {
      final startedAlready =
          TimeText.minutesOf(start) < now.hour * 60 + now.minute;
      return startedAlready ? TaskStatus.done : TaskStatus.todo;
    }
    final roll = random.nextDouble();
    if (roll < _doneShare) return TaskStatus.done;
    return roll < 0.95 ? TaskStatus.missed : TaskStatus.inProgress;
  }
}
