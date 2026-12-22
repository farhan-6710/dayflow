import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/utils/time_text.dart';

/// Start-time order; tasks with no time come first, as web's no-time row.
int byStart(Task a, Task b) =>
    TimeText.minutesOf(a.start ?? '') - TimeText.minutesOf(b.start ?? '');

/// One day's tasks in start-time order, optionally narrowed by a title search.
List<Task> tasksOn(List<Task> tasks, DateTime day, {String search = ''}) {
  final text = search.trim().toLowerCase();
  return tasks.where((task) {
    final date = task.date;
    return date != null &&
        DateFormatters.sameDay(date, day) &&
        task.title.toLowerCase().contains(text);
  }).toList()..sort(byStart);
}

/// One day's client tasks and meetings in start-time order.
List<ClientActivity> activitiesOn(
  List<ClientActivity> activities,
  DateTime day,
) =>
    activities.where((a) => DateFormatters.sameDay(a.date, day)).toList()
      ..sort((a, b) => TimeText.minutesOf(a.time) - TimeText.minutesOf(b.time));

/// Every day's statuses for the calendar dots: its tasks in start-time order,
/// then its client tasks and meetings in the colour of the same task status.
Map<DateTime, List<TaskStatus>> statusesByDay(
  List<Task> tasks,
  List<ClientActivity> activities,
) {
  final sorted = [...tasks]..sort(byStart);
  final byDay = <DateTime, List<TaskStatus>>{};
  for (final task in sorted) {
    final date = task.date;
    if (date == null) continue; // No day, so no calendar dot.
    (byDay[DateFormatters.dayOf(date)] ??= []).add(task.status);
  }
  for (final activity in activities) {
    (byDay[DateFormatters.dayOf(activity.date)] ??= []).add(
      switch (activity.status) {
        ActivityStatus.pending => TaskStatus.todo,
        ActivityStatus.inProgress => TaskStatus.inProgress,
        ActivityStatus.completed => TaskStatus.done,
      },
    );
  }
  return byDay;
}
