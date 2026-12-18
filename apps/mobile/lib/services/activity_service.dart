import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/services/activity_mapping.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/services/list_service.dart';

/// How many client tasks and meetings are open, over all projects.
typedef OpenActivities = ({int tasks, int meetings});

/// The client tasks and meetings (`/activities`), for both portals.
class ActivityService implements ListService<ClientActivity> {
  const ActivityService(this._api);

  final ApiClient _api;

  Future<List<ClientActivity>> fetchForProject(String id) =>
      _fetch('/activities', {'project_id': id});

  Future<List<ClientActivity>> fetchForClient(String id) =>
      _fetch('/activities', {'client_id': id});

  /// Everything on the projects shared with the signed-in client.
  Future<List<ClientActivity>> fetchForPortal() => _fetch('/portal/activities');

  Future<List<ClientActivity>> _fetch(
    String path, [
    Map<String, String>? query,
  ]) async => ActivityMapping.fromAnswer(
    await _api.send('GET', path, query: query) as Json,
  );

  Future<OpenActivities> fetchOpenCount() async {
    final row = await _api.row('GET', '/activities/open-count');
    return (tasks: row['tasks'] as int, meetings: row['meetings'] as int);
  }

  @override
  Future<ClientActivity> create(ClientActivity item) => _save('POST', '', item);

  @override
  Future<ClientActivity> update(ClientActivity item) =>
      _save('PUT', '/${item.id}', item);

  Future<ClientActivity> _save(
    String method,
    String id,
    ClientActivity activity,
  ) async {
    final body = ActivityMapping.toRow(activity);
    return switch (activity) {
      ActivityTask() => ActivityMapping.taskFromRow(
        await _api.row(method, '/activities/tasks$id', body: body),
      ),
      ActivityMeeting() => ActivityMapping.meetingFromRow(
        await _api.row(method, '/activities/meetings$id', body: body),
      ),
    };
  }

  @override
  Future<void> delete(ClientActivity item) =>
      _api.row('DELETE', '/activities/${item.kind.name}s/${item.id}');
}
