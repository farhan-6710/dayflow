import 'package:material_ui/material_ui.dart';

import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/metric.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/utils/date_formatters.dart';

/// The four metric cards, counted from the tasks and projects.
/// Pending: open and due today or later. Overdue: open and due before today.
List<Metric> dashboardMetrics(
  List<Task> tasks,
  List<Project> projects,
  DateTime now,
) {
  final today = DateFormatters.dayOf(now);
  final open = tasks.where((task) => task.status.isOpen);
  final overdue = open
      .where((task) => task.date?.isBefore(today) ?? false)
      .length;
  final done = tasks.where((task) => task.status == TaskStatus.done).length;
  return [
    Metric(
      label: 'Pending',
      value: '${open.length - overdue}',
      icon: Icons.check_circle_outline_rounded,
    ),
    Metric(
      label: 'Overdue',
      value: '$overdue',
      icon: Icons.hourglass_empty_rounded,
      tone: MetricTone.warm,
    ),
    Metric(
      label: 'Projects',
      value: '${projects.where((project) => project.isActive).length}',
      icon: Icons.layers_outlined,
    ),
    Metric(
      label: 'Completed',
      value: '$done',
      icon: Icons.check_circle_outline_rounded,
      tone: MetricTone.amber,
    ),
  ];
}

/// The Weekly insights rows, with weeks starting on Monday (as on web).
List<(String, String)> weeklyInsights(List<Task> tasks, DateTime now) {
  final today = DateFormatters.dayOf(now);
  final weekStart = DateTime(
    today.year,
    today.month,
    today.day - today.weekday + 1,
  );
  final lastWeekStart = DateTime(
    weekStart.year,
    weekStart.month,
    weekStart.day - 7,
  );
  final nextWeekStart = DateTime(
    weekStart.year,
    weekStart.month,
    weekStart.day + 7,
  );

  bool inRange(Task task, DateTime from, DateTime to) {
    final date = task.date;
    return date != null && !date.isBefore(from) && date.isBefore(to);
  }

  int completedIn(DateTime from, DateTime to) => tasks
      .where(
        (task) => task.status == TaskStatus.done && inRange(task, from, to),
      )
      .length;

  final thisWeek = tasks.where(
    (task) => inRange(task, weekStart, nextWeekStart),
  );
  final perWeekday = List.filled(7, 0);
  for (final task in thisWeek) {
    final date = task.date;
    if (date != null) perWeekday[date.weekday - 1]++;
  }
  final busiest = perWeekday.indexOf(
    perWeekday.reduce((a, b) => a > b ? a : b),
  );

  return [
    ('Completed this week', '${completedIn(weekStart, nextWeekStart)}'),
    ('Completed last week', '${completedIn(lastWeekStart, weekStart)}'),
    ('Due this week', '${thisWeek.length}'),
    (
      'Busiest day',
      thisWeek.isEmpty ? 'None yet' : DateFormatters.weekdayNames[busiest],
    ),
  ];
}

/// The Activity snapshot rows: open client tasks, meetings and calls.
List<(String, String)> activitySnapshot(List<ClientActivity> activities) {
  int openOf(ActivityKind kind) => activities
      .where((activity) => activity.kind == kind && activity.status.isOpen)
      .length;
  return [
    ('Open client tasks', '${openOf(ActivityKind.task)}'),
    ('Open meetings', '${openOf(ActivityKind.meeting)}'),
    ('Open calls', '${openOf(ActivityKind.call)}'),
  ];
}
