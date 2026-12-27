import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/portal_project.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/services/activity_service.dart';
import 'package:dayflow/services/api_client.dart';

/// Connect this user to every client with their email and Portal access on.
/// Answers whether they are someone's client.
Future<bool> checkPortalAccess() async {
  final answer = await api.post('/portal-access');
  return answer['has_portal_access'] as bool;
}

/// Get the projects shared with this client.
Future<List<PortalProject>> getPortalProjects() async {
  final rows = await api.getList('/portal/projects');
  return rows.map(PortalProject.fromJson).toList();
}

/// Get the tasks and meetings of every shared project.
Future<List<ClientActivity>> getPortalActivities() async =>
    activitiesFrom(await api.get('/portal/activities'));

/// Get the freelancer's tasks on a shared project, to read.
Future<List<Task>> getPortalTasks(String projectId) async {
  final query = {'project_id': projectId};
  final rows = await api.getList('/portal/tasks', query: query);
  return rows.map(Task.fromJson).toList();
}
