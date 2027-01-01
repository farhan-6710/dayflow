import 'package:dayflow/features/tasks/task_queries.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/utils/move_item.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sample_task.dart';

void main() {
  final tasks = [
    sampleTask('a', DateTime(2026, 12, 9), TaskStatus.todo, '2:00 PM'),
    sampleTask('b', DateTime(2026, 12, 9), TaskStatus.done, '8:00 AM'),
    sampleTask('c', DateTime(2026, 12, 2), TaskStatus.inProgress),
    sampleTask('d', DateTime(2026, 12, 3), TaskStatus.done),
    sampleTask('e', DateTime(2026, 11, 3), TaskStatus.done),
    sampleTask('f', DateTime(2026, 11, 4), TaskStatus.done),
    sampleTask('g', DateTime(2026, 12, 10), TaskStatus.overdue),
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
}
