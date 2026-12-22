import 'package:flutter_test/flutter_test.dart';

import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/features/my_calendar/task_queries.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/utils/move_item.dart';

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

  test('moving an item gives a new list', () {
    const items = ['a', 'b', 'c', 'd'];
    expect(moveItem(items, 0, 2), ['b', 'c', 'a', 'd']);
    expect(moveItem(items, 3, 0), ['d', 'a', 'b', 'c']);
  });

  test('a day lists its tasks in time order and can be searched', () {
    final day = tasksOn(tasks, DateTime(2026, 12, 9));
    expect(day.map((task) => task.id), ['b', 'a']);
    expect(
      tasksOn(tasks, DateTime(2026, 12, 9), search: 'task a'),
      hasLength(1),
    );
    expect(statusesByDay(tasks, const [])[DateTime(2026, 12, 9)], [
      TaskStatus.done,
      TaskStatus.todo,
    ]);
  });

  group('nextReminderLabel', () {
    Reminder reminder(String time, List<bool> days) =>
        Reminder(id: 'r', title: 'R', description: '', time: time, days: days);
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
