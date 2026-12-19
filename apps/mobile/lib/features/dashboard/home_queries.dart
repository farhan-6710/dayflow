import 'package:dayflow/features/tasks/task_queries.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/utils/time_text.dart';

/// The open tasks from before today, the latest first.
List<Task> overdueTasks(List<Task> tasks, DateTime now) {
  final today = DateFormatters.dayOf(now);
  return tasks
      .where(
        (task) => task.status.isOpen && (task.date?.isBefore(today) ?? false),
      )
      .toList()
    ..sort((a, b) => b.date!.compareTo(a.date!));
}

/// The open tasks from tomorrow on, the nearest first.
List<Task> upcomingTasks(List<Task> tasks, DateTime now) {
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  return tasks
      .where(
        (task) =>
            task.status.isOpen && !(task.date?.isBefore(tomorrow) ?? true),
      )
      .toList()
    ..sort((a, b) {
      final byDay = a.date!.compareTo(b.date!);
      return byDay == 0 ? byStart(a, b) : byDay;
    });
}

/// The reminders that will alert, each with its next time, the first one first.
List<(Reminder, DateTime)> nextAlerts(List<Reminder> reminders, DateTime now) =>
    [
      for (final reminder in reminders)
        if (([...reminder.firstAlerts(now)]..sort()).firstOrNull
            case final time?)
          (reminder, time),
    ]..sort((a, b) => a.$2.compareTo(b.$2));

/// What comes next today, a task or a reminder, or null when nothing does.
({String title, String time})? upNext(
  List<Task> tasks,
  List<Reminder> reminders,
  DateTime now,
) {
  final minutes = now.hour * 60 + now.minute;
  final task = tasksOn(tasks, now)
      .where((task) => task.status.isOpen)
      .where((task) => TimeText.minutesOf(task.start ?? '') > minutes)
      .firstOrNull;
  final alert = nextAlerts(
    reminders,
    now,
  ).where((alert) => DateFormatters.sameDay(alert.$2, now)).firstOrNull;
  if (alert != null) {
    final (reminder, time) = alert;
    final isFirst =
        task == null ||
        time.hour * 60 + time.minute <= TimeText.minutesOf(task.start!);
    if (isFirst) return (title: reminder.title, time: reminder.time);
  }
  return task == null ? null : (title: task.title, time: task.start!);
}
