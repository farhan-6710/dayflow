import 'package:dayflow/models/activity_options.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/services/api_answer.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/utils/date_formatters.dart';

/// Tasks and meetings have their own addresses.
String _path(ClientActivity activity) => switch (activity) {
  ActivityTask() => '/activities/tasks',
  ActivityMeeting() => '/activities/meetings',
};

/// Get the tasks and meetings of all the user's projects from [from] to [to],
/// both included, for My Calendar.
Future<List<ClientActivity>> getActivitiesBetween(
  DateTime from,
  DateTime to,
) async {
  final query = {
    'from': DateFormatters.isoDate(from),
    'to': DateFormatters.isoDate(to),
  };
  return activitiesFrom(await api.get('/activities', query: query));
}

/// Get the tasks and meetings of a project.
Future<List<ClientActivity>> getActivities(String projectId) async {
  final query = {'project_id': projectId};
  return activitiesFrom(await api.get('/activities', query: query));
}

/// The tasks and meetings of an answer.
List<ClientActivity> activitiesFrom(Json answer) => [
  for (final row in answer['tasks'] as List<dynamic>)
    ActivityTask.fromJson(row as Json),
  for (final row in answer['meetings'] as List<dynamic>)
    ActivityMeeting.fromJson(row as Json),
];

/// Add a task or meeting.
Future<void> createActivity(ClientActivity activity) =>
    api.post(_path(activity), activity.toJson());

/// Change a task or meeting.
Future<void> updateActivity(ClientActivity activity) =>
    api.put('${_path(activity)}/${activity.id}', activity.toJson());

/// Complete or reopen a task or meeting.
Future<void> updateActivityStatus(
  ClientActivity activity,
  ActivityStatus status,
) => api.patch('${_path(activity)}/${activity.id}', {'status': status.value});

/// Delete a task or meeting.
Future<void> deleteActivity(ClientActivity activity) =>
    api.delete('${_path(activity)}/${activity.id}');
