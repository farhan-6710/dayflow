import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/portal_project.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/services/activity_service.dart';
import 'package:dayflow/services/api_client.dart';

/// Connect this user to every client with their email and Portal access on.
/// Answers whether they are someone's client.
Future<bool> linkPortalUser() async {
  final answer = await api.post('/portal/link');
  return answer['is_client'] as bool;
}

/// Get the projects shared with this client.
Future<List<PortalProject>> getPortalProjects() async {
  final rows = await api.getList('/portal/projects');
  return rows.map(PortalProject.fromJson).toList();
}

/// Get the tasks and meetings of every shared project.
Future<List<ClientActivity>> getPortalActivities() async =>
    activitiesFrom(await api.get('/portal/activities'));

/// Get the freelancer's tasks on the shared projects, to read.
Future<List<Task>> getPortalTasks() async {
  final rows = await api.getList('/portal/tasks');
  return rows.map(Task.fromJson).toList();
}
