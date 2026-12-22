import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/utils/time_text.dart';
import 'package:material_ui/material_ui.dart' show DateUtils;

/// Start-time order; tasks with no time come first, as web's no-time row.
int byStart(Task a, Task b) =>
    TimeText.minutesOf(a.start ?? '') - TimeText.minutesOf(b.start ?? '');

/// One day's tasks in start-time order, optionally narrowed by a title search.
List<Task> tasksOn(List<Task> tasks, DateTime day, {String search = ''}) {
  final text = search.trim().toLowerCase();
  return tasks.where((task) {
    final date = task.date;
    return date != null &&
        DateUtils.isSameDay(date, day) &&
        task.title.toLowerCase().contains(text);
  }).toList()..sort(byStart);
}

/// The open tasks from before today, the latest first.
List<Task> overdueTasks(List<Task> tasks, DateTime now) {
  final today = DateUtils.dateOnly(now);
  return tasks.where((task) {
    final date = task.date;
    return date != null && task.status.isOpen && date.isBefore(today);
  }).toList()..sort((a, b) => b.date!.compareTo(a.date!));
}

/// The open tasks from tomorrow on, the nearest first.
List<Task> upcomingTasks(List<Task> tasks, DateTime now) {
  final tomorrow = DateUtils.addDaysToDate(now, 1);
  return tasks.where((task) {
    final date = task.date;
    return date != null && task.status.isOpen && !date.isBefore(tomorrow);
  }).toList()..sort((a, b) {
    final byDay = a.date!.compareTo(b.date!);
    return byDay == 0 ? byStart(a, b) : byDay;
  });
}

/// One day's client tasks and meetings in start-time order.
List<ClientActivity> activitiesOn(
  List<ClientActivity> activities,
  DateTime day,
) =>
    activities.where((a) => DateUtils.isSameDay(a.date, day)).toList()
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
    byDay.putIfAbsent(DateUtils.dateOnly(date), () => []).add(task.status);
  }
  for (final activity in activities) {
    final status = switch (activity.status) {
      ActivityStatus.pending => TaskStatus.todo,
      ActivityStatus.inProgress => TaskStatus.inProgress,
      ActivityStatus.completed => TaskStatus.done,
    };
    byDay.putIfAbsent(DateUtils.dateOnly(activity.date), () => []).add(status);
  }
  return byDay;
}
