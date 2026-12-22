import 'package:dayflow/features/dashboard/coming_today.dart';
import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/features/tasks/task_queries.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/utils/time_text.dart';
import 'package:flutter_test/flutter_test.dart';

/// What the banner and the cards of Home show.
Task _task(
  String id,
  DateTime date,
  TaskStatus status, [
  String start = '9:00 AM',
]) => Task(id: id, title: 'Task $id', date: date, start: start, status: status);

void main() {
  // Wednesday 9 December 2026, 1 PM.
  final now = DateTime(2026, 12, 9, 13);
  final tasks = [
    _task('a', DateTime(2026, 12, 9), TaskStatus.todo, '2:00 PM'),
    _task('b', DateTime(2026, 12, 9), TaskStatus.done, '8:00 AM'),
    _task('c', DateTime(2026, 12, 2), TaskStatus.inProgress),
    _task('d', DateTime(2026, 12, 3), TaskStatus.done),
    _task('e', DateTime(2026, 11, 3), TaskStatus.done),
    _task('f', DateTime(2026, 11, 4), TaskStatus.done),
    _task('g', DateTime(2026, 12, 10), TaskStatus.overdue),
  ];

  test('overdue tasks are the open ones before today, latest first', () {
    final late = [
      _task('h', DateTime(2026, 11, 20), TaskStatus.todo),
      _task('i', DateTime(2026, 11, 19), TaskStatus.overdue),
      ...tasks,
    ];
    expect(overdueTasks(late, now).map((task) => task.id), ['c', 'h', 'i']);
  });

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

  test('upcoming tasks are the open ones from tomorrow on', () {
    final later = [
      _task('y', DateTime(2026, 12, 12), TaskStatus.todo),
      _task('x', DateTime(2026, 12, 10), TaskStatus.todo),
      ...tasks,
    ];
    // Task g is marked Overdue but not done, so it still counts
    expect(upcomingTasks(later, now).map((task) => task.id), ['x', 'g', 'y']);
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
