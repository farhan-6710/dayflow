import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/services/activity_service.dart';
import 'package:dayflow/services/task_service.dart';
import 'package:material_ui/material_ui.dart' show DateUtils;

/// What My Calendar has loaded: the tasks, client tasks and meetings of one
/// month, and of the selected day when that is in another month.
class CalendarMonth {
  const CalendarMonth({
    required this.month,
    required this.selected,
    required this.tasks,
    required this.activities,
  });

  final DateTime month;
  final DateTime selected;
  final List<Task> tasks;
  final List<ClientActivity> activities;

  /// Whether the tasks of [day] are here. Without this check, a day that is
  /// still loading would look like a day with nothing planned.
  bool hasDay(DateTime day) =>
      DateUtils.isSameMonth(day, month) || DateUtils.isSameDay(day, selected);

  /// Only the work for one client, or everything without [clientId].
  CalendarMonth forClient(String? clientId) => CalendarMonth(
    month: month,
    selected: selected,
    tasks: [
      for (final task in tasks)
        if (clientId == null || task.clientId == clientId) task,
    ],
    activities: [
      for (final activity in activities)
        if (clientId == null || activity.clientId == clientId) activity,
    ],
  );
}

/// Load the month that shows, and the [selected] day.
Future<CalendarMonth> getCalendarMonth(
  DateTime month,
  DateTime selected,
) async {
  final weeks = weeksOf(month);
  final (first, last) = (weeks.first.first, weeks.last.last);
  final isInWeeks = !selected.isBefore(first) && !selected.isAfter(last);
  final periods = [(first, last), if (!isInWeeks) (selected, selected)];

  // All at the same time
  final (tasks, activities) = await (
    Future.wait([for (final (from, to) in periods) getTasksBetween(from, to)]),
    Future.wait([
      for (final (from, to) in periods) getActivitiesBetween(from, to),
    ]),
  ).wait;
  return CalendarMonth(
    month: month,
    selected: selected,
    tasks: [for (final list in tasks) ...list],
    activities: [for (final list in activities) ...list],
  );
}

/// The whole weeks that cover [month], Sunday first.
List<List<DateTime>> weeksOf(DateTime month) {
  final days = DateUtils.getDaysInMonth(month.year, month.month);
  // The days before the first one in its week. Sunday is 7, so 0 here
  final before = DateTime(month.year, month.month).weekday % 7;
  final count = ((before + days) / 7).ceil();
  // Day 0 and below, and above the last one, are of the months around it
  DateTime dayAt(int week, int weekday) =>
      DateTime(month.year, month.month, 1 - before + week * 7 + weekday);
  return [
    for (var week = 0; week < count; week++)
      [for (var weekday = 0; weekday < 7; weekday++) dayAt(week, weekday)],
  ];
}
