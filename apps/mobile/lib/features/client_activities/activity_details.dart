import 'package:dayflow/models/app_portal.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/utils/date_formatters.dart';

/// The small text under a title: when, the priority or venue, and who raised it.
String activityDetails(ClientActivity activity, AppPortal side) {
  final day = DateFormatters.weekdayMonthDay(activity.date);
  final details = switch (activity) {
    ActivityTask() =>
      'Due $day, ${activity.time} · ${activity.priority.label} priority',
    ActivityMeeting() =>
      '$day, ${activity.time} to ${activity.endTime} · ${activity.venue.label}',
  };
  return [
    // Only a list across projects names them
    if (side.isClient && activity.projectName.isNotEmpty) activity.projectName,
    details,
    if (activity.isFromClient) 'Raised by ${side.isClient ? 'you' : 'client'}',
  ].join(' · ');
}
