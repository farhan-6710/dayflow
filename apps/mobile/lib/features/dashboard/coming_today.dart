import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/features/tasks/task_queries.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/utils/time_text.dart';
import 'package:material_ui/material_ui.dart' show DateUtils;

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
  final minutesNow = now.hour * 60 + now.minute;
  final coming = <ComingItem>[];
  for (final alert in nextAlerts(reminders, now)) {
    if (!DateUtils.isSameDay(alert.time, now)) continue;
    coming.add((
      title: alert.reminder.title,
      time: alert.reminder.time,
      minutes: alert.time.hour * 60 + alert.time.minute,
      isReminder: true,
    ));
  }
  for (final task in tasksOn(tasks, now)) {
    final start = task.start ?? '';
    final minutes = TimeText.minutesOf(start);
    if (!task.status.isOpen || minutes <= minutesNow) continue;
    coming.add((
      title: task.title,
      time: start,
      minutes: minutes,
      isReminder: false,
    ));
  }
  return coming..sort((a, b) => a.minutes.compareTo(b.minutes));
}
