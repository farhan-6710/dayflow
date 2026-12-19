import 'package:dayflow/models/reference_link.dart';
import 'package:dayflow/services/api_client.dart';

/// Get the links of a project.
Future<List<ReferenceLink>> getLinks(String projectId) async {
  final query = {'project_id': projectId};
  final rows = await api.getList('/project-links', query: query);
  return rows.map(ReferenceLink.fromJson).toList();
}

/// Add a link.
Future<void> createLink(ReferenceLink link) =>
    api.post('/project-links', link.toJson());

/// Change a link.
Future<void> updateLink(ReferenceLink link) =>
    api.put('/project-links/${link.id}', link.toJson());

/// Delete a link.
Future<void> deleteLink(String id) => api.delete('/project-links/$id');
