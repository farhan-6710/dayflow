import 'package:dayflow/features/my_calendar/task_queries.dart';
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

/// A task or reminder that is still to come today, `minutes` after midnight.
typedef ComingItem = ({
  String title,
  String time,
  int minutes,
  bool isReminder,
});

/// The open tasks and the reminders still to come today, the first one first.
List<ComingItem> comingToday(
  List<Task> tasks,
  List<Reminder> reminders,
  DateTime now,
) {
  final minutes = now.hour * 60 + now.minute;
  return [
    for (final (reminder, time) in nextAlerts(reminders, now))
      if (DateFormatters.sameDay(time, now))
        (
          title: reminder.title,
          time: reminder.time,
          minutes: time.hour * 60 + time.minute,
          isReminder: true,
        ),
    for (final task in tasksOn(tasks, now))
      if (task.status.isOpen && TimeText.minutesOf(task.start ?? '') > minutes)
        (
          title: task.title,
          time: task.start!,
          minutes: TimeText.minutesOf(task.start!),
          isReminder: false,
        ),
  ]..sort((a, b) => a.minutes.compareTo(b.minutes));
}
