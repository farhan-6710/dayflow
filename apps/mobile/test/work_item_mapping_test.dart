import 'package:flutter_test/flutter_test.dart';

import 'package:dayflow/models/task.dart';
import 'package:dayflow/services/work_item_mapping.dart';

/// Task and todo rows in the shape web stores them.
void main() {
  test('a task row maps both ways and leaves priority alone', () {
    final task = WorkItemMapping.taskFromRow({
      'id': 't1',
      'title': 'Ship it',
      'status': 'in_progress',
      'due_date': '2026-12-09',
      'due_time': '2:00 PM',
    });
    expect(task.date, DateTime(2026, 12, 9));
    expect(task.status, TaskStatus.inProgress);
    expect(task.end, '3:00 PM');
    expect(WorkItemMapping.taskToRow(task), {
      'title': 'Ship it',
      'status': 'in_progress',
      'due_date': '2026-12-09',
      'due_time': '2:00 PM',
    });
  });

  test('a task with no day and no time stays that way', () {
    final task = WorkItemMapping.taskFromRow({
      'id': 't2',
      'title': 'Someday',
      'status': 'todo',
      'due_date': null,
      'due_time': null,
    });
    expect(task.date, isNull);
    expect(task.end, isNull);
    expect(WorkItemMapping.taskToRow(task)['due_date'], isNull);
  });

  test('a todo row maps status and description', () {
    final todo = WorkItemMapping.todoFromRow({
      'id': 'd1',
      'title': 'Invoice',
      'description': null,
      'status': 'completed',
    });
    expect(todo.done, isTrue);
    expect(todo.details, '');
    expect(WorkItemMapping.todoToRow(todo), {
      'title': 'Invoice',
      'description': null,
      'status': 'completed',
    });
  });
}
