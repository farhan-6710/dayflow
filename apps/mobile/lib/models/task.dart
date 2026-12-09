import 'package:dayflow/models/has_id.dart';

/// A task's state, with the same four values and labels as the web app.
enum TaskStatus {
  todo('To do'),
  inProgress('In progress'),
  done('Completed'),
  missed('Missed');

  const TaskStatus(this.label);

  final String label;

  /// Still waiting to be finished.
  bool get isOpen => this == todo || this == inProgress;
}

/// A calendar task. Times are display text ("2:00 PM"), as the database stores them.
class Task implements HasId {
  const Task({
    required this.id,
    required this.title,
    required this.date,
    required this.start,
    required this.end,
    this.status = TaskStatus.todo,
  });

  @override
  final String id;
  final String title;

  /// The day it is due, at midnight.
  final DateTime date;
  final String start;
  final String end;
  final TaskStatus status;
}
