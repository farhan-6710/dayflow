import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/utils/date_formatters.dart';

/// The small details under an activity's title: project, when, and its
/// priority, venue or length. Pure Dart, so it is unit tested.
List<String> activityMeta(ClientActivity activity, String projectName) {
  final day = DateFormatters.weekdayMonthDay(activity.date);
  return [
    projectName,
    ...switch (activity) {
      ActivityTask(:final priority) => [
        'Due $day, ${activity.time}',
        '${priority.label} priority',
      ],
      ActivityMeeting(:final endTime, :final venue) => [
        '$day, ${activity.time} to $endTime',
        venue.label,
      ],
      ActivityCall(:final durationMinutes) => [
        '$day, ${activity.time}',
        '$durationMinutes min',
      ],
    },
  ];
}

/// The four totals shown above a project's or client's activities.
({int openTasks, int doneTasks, int meetings, int calls}) activityTotals(
  List<ClientActivity> activities,
) {
  final tasks = activities.whereType<ActivityTask>();
  final open = tasks.where((task) => task.status.isOpen).length;
  return (
    openTasks: open,
    doneTasks: tasks.length - open,
    meetings: activities.whereType<ActivityMeeting>().length,
    calls: activities.whereType<ActivityCall>().length,
  );
}
