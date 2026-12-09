import 'package:dayflow/features/client_activities/activity_kind_values.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/utils/date_formatters.dart';

/// Builds the task, meeting or call the activity form describes.
ClientActivity buildActivity({
  required ActivityKind kind,
  required String id,
  required String projectId,
  required String title,
  required String description,
  required ActivityStatus status,
  required RaisedBy raisedBy,
  required ActivityKindValues values,
}) {
  final date = DateFormatters.dayOf(values.date);
  final time = values.time.text;
  return switch (kind) {
    ActivityKind.task => ActivityTask(
      id: id,
      projectId: projectId,
      title: title,
      description: description,
      status: status,
      raisedBy: raisedBy,
      date: date,
      time: time,
      priority: values.priority,
    ),
    ActivityKind.meeting => ActivityMeeting(
      id: id,
      projectId: projectId,
      title: title,
      description: description,
      status: status,
      raisedBy: raisedBy,
      date: date,
      time: time,
      endTime: values.endTime.text,
      venue: values.venue,
    ),
    ActivityKind.call => ActivityCall(
      id: id,
      projectId: projectId,
      title: title,
      description: description,
      status: status,
      raisedBy: raisedBy,
      date: date,
      time: time,
      durationMinutes: values.durationMinutes,
    ),
  };
}
