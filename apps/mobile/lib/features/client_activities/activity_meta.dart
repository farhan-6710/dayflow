import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/utils/date_formatters.dart';

/// The small details under an activity's title: its project when the page shows several, when, and its
/// priority or venue. Pure Dart, so it is unit tested.
List<String> activityMeta(ClientActivity activity, String? projectName) {
  final day = DateFormatters.weekdayMonthDay(activity.date);
  return [
    ?projectName,
    ...switch (activity) {
      ActivityTask(:final priority) => [
        'Due $day, ${activity.time}',
        '${priority.label} priority',
      ],
      ActivityMeeting(:final endTime, :final venue) => [
        '$day, ${activity.time} to $endTime',
        venue.label,
      ],
    },
  ];
}

/// The four totals shown above a project's or client's activities.
({int openTasks, int doneTasks, int openMeetings, int doneMeetings})
activityTotals(List<ClientActivity> activities) {
  int count<T extends ClientActivity>({required bool isOpen}) => activities
      .whereType<T>()
      .where((activity) => activity.status.isOpen == isOpen)
      .length;
  return (
    openTasks: count<ActivityTask>(isOpen: true),
    doneTasks: count<ActivityTask>(isOpen: false),
    openMeetings: count<ActivityMeeting>(isOpen: true),
    doneMeetings: count<ActivityMeeting>(isOpen: false),
  );
}
