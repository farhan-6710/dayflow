import 'package:dayflow/models/project.dart';
import 'package:dayflow/services/api_client.dart';

/// Get all projects.
Future<List<Project>> getProjects() async {
  final rows = await api.getList('/projects');
  return rows.map(Project.fromJson).toList();
}

/// Add a project. It starts active. A null [clientId] makes it personal.
Future<Project> createProject({
  required String name,
  required String colorHex,
  required String? clientId,
}) async {
  final body = {'name': name, 'color_hex': colorHex, 'project_for': clientId};
  return Project.fromJson(await api.post('/projects', body));
}

/// Change a project.
Future<void> updateProject(
  String id, {
  required String name,
  required String colorHex,
  required String? clientId,
}) => api.put('/projects/$id', {
  'name': name,
  'color_hex': colorHex,
  'project_for': clientId,
});

/// Mark a project active or inactive.
Future<void> updateProjectStatus(String id, {required bool isActive}) =>
    api.patch('/projects/$id', {'is_active': isActive});

/// Delete a project, with its notes, links, activities and chat.
Future<void> deleteProject(String id) => api.delete('/projects/$id');
