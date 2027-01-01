import 'package:dayflow/models/task.dart';

/// A task with only what the order and the counts of tasks look at.
Task sampleTask(
  String id,
  DateTime date,
  TaskStatus status, [
  String start = '9:00 AM',
]) => Task(id: id, title: 'Task $id', date: date, start: start, status: status);
