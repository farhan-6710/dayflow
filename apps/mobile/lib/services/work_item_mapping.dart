import 'package:dayflow/models/task.dart';
import 'package:dayflow/models/todo.dart';
import 'package:dayflow/utils/date_formatters.dart';

/// Converts `tasks` and `todos` rows to models and back, as web stores them.
abstract final class WorkItemMapping {
  static Task taskFromRow(Map<String, dynamic> row) {
    final date = row['due_date'] as String?;
    return Task(
      id: row['id'] as String,
      title: row['title'] as String,
      date: date == null ? null : DateTime.parse(date),
      start: row['due_time'] as String?,
      status: TaskStatus.values.firstWhere(
        (status) => status.dbValue == row['status'],
        orElse: () => TaskStatus.todo,
      ),
      description: row['description'] as String?,
      priority: row['priority'] as String,
    );
  }

  static Map<String, Object?> taskToRow(Task task) {
    final date = task.date;
    return {
      'title': task.title,
      'description': task.description,
      'priority': task.priority,
      'status': task.status.dbValue,
      'due_date': date == null ? null : DateFormatters.isoDate(date),
      'due_time': task.start,
    };
  }

  static Todo todoFromRow(Map<String, dynamic> row) => Todo(
    id: row['id'] as String,
    title: row['title'] as String,
    details: row['description'] as String? ?? '',
    done: row['status'] == 'completed',
  );

  static Map<String, Object?> todoToRow(Todo todo) => {
    'title': todo.title,
    'description': todo.details.isEmpty ? null : todo.details,
    'status': todo.done ? 'completed' : 'pending',
  };
}
