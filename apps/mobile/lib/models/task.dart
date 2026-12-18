import 'package:material_ui/material_ui.dart' show TimeOfDay;

import 'package:dayflow/models/has_id.dart';
import 'package:dayflow/utils/time_text.dart';

/// A task's state, with the same four values and labels as the web app.
enum TaskStatus {
  todo('To do', 'todo'),
  inProgress('In progress', 'in_progress'),
  done('Completed', 'done'),
  missed('Missed', 'missed');

  const TaskStatus(this.label, this.dbValue);

  final String label;

  /// The value in `tasks.status`.
  final String dbValue;

  /// Still waiting to be finished.
  bool get isOpen => this == todo || this == inProgress;
}

/// A calendar task: one `tasks` row. Times are display text ("2:00 PM"),
/// as the database stores them. The app doesn't show [description] and
/// [priority], but sends them back unchanged on every save.
class Task implements HasId {
  const Task({
    required this.id,
    required this.title,
    required this.date,
    required this.start,
    this.status = TaskStatus.todo,
    this.description,
    this.priority = 'medium',
  });

  /// How long a task lasts on the calendar, as on web.
  static const minutes = 60;

  @override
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

  /// When it ends: [minutes] after [start].
  String? get end {
    final time = TimeText.parse(start ?? '');
    if (time == null) return null;
    final total = (time.hour * 60 + time.minute + minutes) % (24 * 60);
    return TimeText.format(TimeOfDay(hour: total ~/ 60, minute: total % 60));
  }
}
