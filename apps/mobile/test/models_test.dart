import 'package:dayflow/features/client_activities/activity_details.dart';
import 'package:dayflow/models/app_portal.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/models/todo.dart';
import 'package:flutter_test/flutter_test.dart';

/// The JSON of the API, read and written back in the same shape.
void main() {
  test('a task keeps what the app does not show', () {
    final json = {
      'title': 'Ship it',
      'description': 'Before lunch',
      'priority': 'high',
      'status': 'in_progress',
      'due_date': '2026-12-09',
      'due_time': '2:00 PM',
      'project_id': 'p2',
    };
    final task = Task.fromJson({'id': 't1', ...json});
    expect(task.date, DateTime(2026, 12, 9));
    expect(task.status, TaskStatus.inProgress);
    expect(task.end, '3:00 PM');
    expect(task.toJson(), json);
  });

  test('a task with no day and no time stays that way', () {
    final json = {
      'title': 'Someday',
      'description': null,
      'priority': 'low',
      'status': 'todo',
      'due_date': null,
      'due_time': null,
      'project_id': null,
    };
    final task = Task.fromJson({'id': 't2', ...json});
    expect(task.end, isNull);
    expect(task.toJson(), json);
  });

  test('a todo sends its text, not its tick', () {
    final todo = Todo.fromJson({
      'id': 'd1',
      'title': 'Invoice',
      'description': null,
      'status': 'completed',
    });
    expect(todo.isDone, isTrue);
    expect(todo.toJson(), {'title': 'Invoice', 'description': null});
  });

  test('a client task and a meeting keep their own fields', () {
    final task = {
      'project_id': 'p',
      'raised_by': 'client',
      'title': 'T',
      'description': null,
      'status': 'in_progress',
      'eta_date': '2026-12-10',
      'eta_time': '9:00 AM',
      'priority': 'medium',
    };
    final meeting = {
      'project_id': 'p',
      'raised_by': 'workspace',
      'title': 'M',
      'description': 'Bring the plan',
      'status': 'completed',
      'from_date': '2026-12-10',
      'from_time': '3:00 PM',
      'to_date': '2026-12-11',
      'to_time': '4:00 PM',
      'venue': 'client_location',
    };
    final savedTask = ActivityTask.fromJson({'id': 't', ...task});
    final savedMeeting = ActivityMeeting.fromJson({'id': 'm', ...meeting});
    expect(savedTask.toJson(), task);
    expect(savedMeeting.toJson(), meeting);
    expect(savedTask.isOpen, isTrue);
    expect(savedMeeting.isOpen, isFalse);
    expect(
      activityDetails(savedTask, AppPortal.workspace),
      'Due Thu, Dec 10, 9:00 AM · Medium priority · Raised by client',
    );
    expect(
      activityDetails(savedMeeting, AppPortal.workspace),
      'Thu, Dec 10, 3:00 PM to 4:00 PM · Client location',
    );
  });
}
