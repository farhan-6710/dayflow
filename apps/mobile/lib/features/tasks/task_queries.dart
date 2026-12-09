import 'package:dayflow/models/task.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/utils/time_text.dart';

/// Start-time order; tasks with no time come first, as web's no-time row.
int byStart(Task a, Task b) =>
    TimeText.minutesOf(a.start ?? '') - TimeText.minutesOf(b.start ?? '');

/// One day's tasks in start-time order, optionally narrowed by a title search.
List<Task> tasksOn(List<Task> tasks, DateTime day, {String query = ''}) {
  final search = query.trim().toLowerCase();
  return tasks.where((task) {
    final date = task.date;
    return date != null &&
        DateFormatters.sameDay(date, day) &&
        task.title.toLowerCase().contains(search);
  }).toList()..sort(byStart);
}

/// Every day's task statuses in start-time order, for the calendar dots.
Map<DateTime, List<TaskStatus>> statusesByDay(List<Task> tasks) {
  final sorted = [...tasks]..sort(byStart);
  final byDay = <DateTime, List<TaskStatus>>{};
  for (final task in sorted) {
    final date = task.date;
    if (date == null) continue; // No day, so no calendar dot.
    (byDay[DateFormatters.dayOf(date)] ??= []).add(task.status);
  }
  return byDay;
}
