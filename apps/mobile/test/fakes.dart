import 'package:dayflow/constants/dummy_data/dummy_reminders.dart';
import 'package:dayflow/constants/dummy_data/dummy_tasks.dart';
import 'package:dayflow/constants/dummy_data/dummy_todos.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/models/todo.dart';
import 'package:dayflow/services/app_services.dart';
import 'package:dayflow/services/reminder_service.dart';
import 'package:dayflow/services/task_service.dart';
import 'package:dayflow/services/todo_service.dart';

import 'fake_auth_alerts.dart';

/// Services that never touch the network or the phone, for widget tests.
AppServices fakeServices() => AppServices(
  auth: FakeAuthService(),
  reminders: FakeReminderService(),
  alerts: FakeReminderAlerts(),
  tasks: FakeTaskService(),
  todos: FakeTodoService(),
);

/// The sample tasks, built around today, kept in memory.
class FakeTaskService implements TaskService {
  final _rows = DummyTasks.build(DateTime.now());
  int _next = 0;

  @override
  Future<List<Task>> fetchAll() async => [..._rows];

  @override
  Future<Task> create(Task task) async {
    final saved = Task(
      id: 'saved-task-${_next++}',
      title: task.title,
      date: task.date,
      start: task.start,
      status: task.status,
    );
    _rows.add(saved);
    return saved;
  }

  @override
  Future<Task> update(Task task) async => task;

  @override
  Future<void> delete(String id) async => _rows.removeWhere((t) => t.id == id);
}

/// The sample todos, kept in memory.
class FakeTodoService implements TodoService {
  final _rows = [...DummyTodos.all];
  int _next = 0;

  @override
  Future<List<Todo>> fetchAll() async => [..._rows];

  @override
  Future<Todo> create(Todo todo) async {
    final saved = Todo(
      id: 'saved-todo-${_next++}',
      title: todo.title,
      details: todo.details,
      done: todo.done,
    );
    _rows.insert(0, saved);
    return saved;
  }

  @override
  Future<Todo> update(Todo todo) async => todo;

  @override
  Future<void> reorder(List<String> orderedIds) async {}

  @override
  Future<void> delete(String id) async => _rows.removeWhere((t) => t.id == id);
}

/// The sample reminders, kept in memory.
class FakeReminderService implements ReminderService {
  final _rows = [...DummyReminders.all];
  int _next = 0;

  @override
  Future<List<Reminder>> fetchAll() async => [..._rows];

  @override
  Future<Reminder> create(Reminder reminder) async {
    final saved = Reminder(
      id: 'saved-${_next++}',
      title: reminder.title,
      description: reminder.description,
      time: reminder.time,
      days: reminder.days,
      isDisabled: reminder.isDisabled,
      disabledUntil: reminder.disabledUntil,
    );
    _rows.add(saved);
    return saved;
  }

  @override
  Future<Reminder> update(Reminder reminder) async => reminder;

  @override
  Future<void> delete(String id) async => _rows.removeWhere((r) => r.id == id);
}
