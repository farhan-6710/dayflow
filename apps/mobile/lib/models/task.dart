import 'package:material_ui/material_ui.dart' show TimeOfDay;

import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/utils/time_text.dart';

/// A task's state, with the same four values and labels as the web app.
enum TaskStatus {
  todo('To do', 'todo'),
  inProgress('In progress', 'in_progress'),
  done('Completed', 'done'),
  overdue('Overdue', 'overdue');

  const TaskStatus(this.label, this.value);

  final String label;

  /// What the API uses.
  final String value;

  /// Still waiting to be finished.
  bool get isOpen => this == todo || this == inProgress;
}

/// A calendar task. Times are display text ("2:00 PM"),
/// as the database stores them. The app doesn't show [description] and
/// [priority], but sends them back unchanged on every save.
/// [projectId] is its project, or null for a personal task. The server adds
/// the project's name and client, which are only read.
class Task {
  const Task({
    required this.id,
    required this.title,
    required this.date,
    required this.start,
    this.status = TaskStatus.todo,
    this.description,
    this.priority = 'medium',
    this.projectId,
    this.projectName,
    this.clientId,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    final date = json['due_date'] as String?;
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      date: date == null ? null : DateTime.parse(date),
      start: json['due_time'] as String?,
      status: TaskStatus.values.firstWhere(
        (status) => status.value == json['status'],
        orElse: () => TaskStatus.todo,
      ),
      description: json['description'] as String?,
      priority: json['priority'] as String,
      projectId: json['project_id'] as String?,
      projectName: json['project_name'] as String?,
      clientId: json['client_id'] as String?,
    );
  }

  /// How long a task lasts on the calendar, as on web.
  static const minutes = 60;

  final String id;
  final String title;

  /// The day it is due, at midnight. Null for a task with no day (web and
  /// the assistant can make them); the calendar then has nowhere to show it.
  final DateTime? date;

  /// When it starts, or null for no time.
  final String? start;
  final TaskStatus status;
  final String? description;
  final String priority;
  final String? projectId;
  final String? projectName;
  final String? clientId;

  /// When it ends: [minutes] after [start].
  String? get end {
    final time = TimeText.parse(start ?? '');
    if (time == null) return null;
    final total = (time.hour * 60 + time.minute + minutes) % (24 * 60);
    return TimeText.format(TimeOfDay(hour: total ~/ 60, minute: total % 60));
  }

  Task withStatus(TaskStatus status) => Task(
    id: id,
    title: title,
    date: date,
    start: start,
    status: status,
    description: description,
    priority: priority,
    projectId: projectId,
    projectName: projectName,
    clientId: clientId,
  );

  Map<String, dynamic> toJson() {
    final date = this.date;
    return {
      'title': title,
      'description': description,
      'priority': priority,
      'status': status.value,
      'due_date': date == null ? null : DateFormatters.isoDate(date),
      'due_time': start,
      'project_id': projectId,
    };
  }
}
