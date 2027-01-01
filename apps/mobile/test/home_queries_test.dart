import 'package:dayflow/features/dashboard/coming_today.dart';
import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/features/tasks/task_queries.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/utils/time_text.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sample_task.dart';

/// What the banner and the cards of Home show.
void main() {
  // Wednesday 9 December 2026, 1 PM.
  final now = DateTime(2026, 12, 9, 13);
  final tasks = [
    sampleTask('a', DateTime(2026, 12, 9), TaskStatus.todo, '2:00 PM'),
    sampleTask('b', DateTime(2026, 12, 9), TaskStatus.done, '8:00 AM'),
  ];

  test('what is still to come today, tasks and reminders, in order', () {
    Reminder at(String time) => Reminder(
      id: 'r',
      title: 'R',
      description: '',
      time: time,
      days: List.filled(7, true),
    );
    // Task a is open and due today at 2:00 PM; it is 1 PM.
    List<String> titles(List<Task> tasks, String time) => [
      for (final item in comingToday(tasks, [at(time)], now)) item.title,
    ];
    expect(titles(tasks, '6:00 PM'), ['Task a', 'R']);
    expect(titles(tasks, '1:30 PM'), ['R', 'Task a']);
    expect(titles(const [], '7:00 AM'), isEmpty);
  });

  test('upcoming tasks come by day, and each day by time', () {
    final later = [
      sampleTask('y', DateTime(2026, 12, 12), TaskStatus.todo),
      sampleTask('late', DateTime(2026, 12, 10), TaskStatus.todo, '5:00 PM'),
      sampleTask('early', DateTime(2026, 12, 10), TaskStatus.todo, '8:00 AM'),
    ];
    expect(byDayAndStart(later).map((task) => task.id), ['early', 'late', 'y']);
  });

  test('reminders come in the order they alert', () {
    Reminder at(String id, String time, {bool isDisabled = false}) => Reminder(
      id: id,
      title: id,
      description: '',
      time: time,
      days: List.filled(7, true),
      isDisabled: isDisabled,
    );
    final reminders = [
      at('tomorrow', '7:00 AM'),
      at('tonight', '9:00 PM'),
      at('soon', '2:00 PM'),
      at('off', '1:30 PM', isDisabled: true),
    ];
    expect(nextAlerts(reminders, now).map((alert) => alert.reminder.id), [
      'soon',
      'tonight',
      'tomorrow',
    ]);
    expect(nextReminderTime(reminders.first, now), 'Tomorrow, 7:00 AM');
  });

  test('a number of minutes reads as hours and minutes', () {
    expect([42, 120, 125].map(TimeText.span), ['42m', '2h', '2h 5m']);
  });
}
