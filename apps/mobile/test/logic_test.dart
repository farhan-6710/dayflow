import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/dashboard/completion_data.dart';
import 'package:dayflow/features/dashboard/dashboard_stats.dart';
import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/features/tasks/task_queries.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/models/task.dart';

Task _task(
  String id,
  DateTime date,
  TaskStatus status, [
  String start = '9:00 AM',
]) => Task(
  id: id,
  title: 'Task $id',
  date: date,
  start: start,
  end: '11:00 PM',
  status: status,
);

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
    _task('g', DateTime(2026, 12, 10), TaskStatus.missed),
  ];

  test('metrics count pending, overdue and completed tasks', () {
    final values = dashboardMetrics(tasks, const [], now).map((m) => m.value);
    expect(values, ['1', '1', '0', '4']);
  });

  test('weekly insights use Monday-to-Sunday weeks', () {
    expect(weeklyInsights(tasks, now), [
      ('Completed this week', '1'),
      ('Completed last week', '1'),
      ('Due this week', '3'),
      ('Busiest day', 'Wednesday'),
    ]);
  });

  test('completion data compares a month with the month before', () {
    final data = CompletionData.fromTasks(tasks, DateTime(2026, 12), now);
    expect(data.completed, hasLength(31));
    expect(data.completedTotal, 2);
    expect(data.previousTotal, 2);
    expect(data.changePercent, 0);
    expect(data.maxValue, 4);
    expect(data.dayLabels.first, 'Dec 1');
  });

  test('the month in progress compares only the days so far', () {
    final early = DateTime(2026, 12, 3, 13);
    final data = CompletionData.fromTasks(tasks, DateTime(2026, 12), early);
    expect(data.completedTotal, 1); // Only Dec 3; Dec 9 is later.
    expect(data.previousTotal, 1); // Only Nov 3; Nov 4 is later.
  });

  test('a day lists its tasks in time order and can be searched', () {
    final day = tasksOn(tasks, DateTime(2026, 12, 9));
    expect(day.map((task) => task.id), ['b', 'a']);
    expect(
      tasksOn(tasks, DateTime(2026, 12, 9), query: 'task a'),
      hasLength(1),
    );
    expect(statusesByDay(tasks)[DateTime(2026, 12, 9)], [
      TaskStatus.done,
      TaskStatus.todo,
    ]);
  });

  group('nextReminderLabel', () {
    Reminder reminder(String time, List<bool> days) => Reminder(
      id: 'r',
      title: 'R',
      description: '',
      time: time,
      icon: Icons.alarm,
      days: days,
    );
    const everyDay = [true, true, true, true, true, true, true];

    test('is today when the time is still to come', () {
      expect(
        nextReminderLabel(reminder('6:00 PM', everyDay), now),
        'Next: Today, 6:00 PM',
      );
    });

    test('is tomorrow when today has passed', () {
      expect(
        nextReminderLabel(reminder('7:00 AM', everyDay), now),
        'Next: Tomorrow, 7:00 AM',
      );
    });

    test('names the weekday further ahead', () {
      const mondays = [true, false, false, false, false, false, false];
      expect(
        nextReminderLabel(reminder('7:00 AM', mondays), now),
        'Next: Monday, 7:00 AM',
      );
    });
  });
}
