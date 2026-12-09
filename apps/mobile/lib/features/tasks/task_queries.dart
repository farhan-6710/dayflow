import 'package:dayflow/models/task.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/utils/time_text.dart';

/// One day's tasks in start-time order, optionally narrowed by a title search.
List<Task> tasksOn(List<Task> tasks, DateTime day, {String query = ''}) {
  final search = query.trim().toLowerCase();
  return tasks
      .where(
        (task) =>
            DateFormatters.sameDay(task.date, day) &&
            task.title.toLowerCase().contains(search),
      )
      .toList()
    ..sort((a, b) => TimeText.minutesOf(a.start) - TimeText.minutesOf(b.start));
}

/// Every day's task statuses in start-time order, for the calendar dots.
Map<DateTime, List<TaskStatus>> statusesByDay(List<Task> tasks) {
  final sorted = [...tasks]
    ..sort((a, b) => TimeText.minutesOf(a.start) - TimeText.minutesOf(b.start));
  final byDay = <DateTime, List<TaskStatus>>{};
  for (final task in sorted) {
    (byDay[DateFormatters.dayOf(task.date)] ??= []).add(task.status);
  }
  return byDay;
}
