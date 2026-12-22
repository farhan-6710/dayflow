import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/services/api_client.dart';

/// Tasks and meetings have their own addresses.
String _path(ClientActivity activity) => switch (activity) {
  ActivityTask() => '/activities/tasks',
  ActivityMeeting() => '/activities/meetings',
};

/// Get the tasks and meetings of all the user's projects, for My Calendar.
Future<List<ClientActivity>> getAllActivities() async =>
    activitiesFrom(await api.get('/activities'));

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
