import 'package:dayflow/app/app_tab.dart';
import 'package:dayflow/features/assistant/tools/assistant_tool_answers.dart';
import 'package:dayflow/services/api_answer.dart';
import 'package:dayflow/services/api_client.dart';

/// Projects by name or client.
Future<Json> findProjects(Json args) async {
  final query = textArg(args, 'query');
  final onlyActive = args['active_only'] == true;
  final rows = await api.getList('/projects');
  final projects = rows.where((project) {
    if (onlyActive && project['is_active'] != true) return false;
    final text = '${project['name']} ${project['project_for_label']}';
    return matchesQuery(text, query);
  }).toList();
  return {
    'projects': [
      for (final project in projects.take(maxResults))
        {
          'name': project['name'],
          'client': project['project_for_label'],
          'active': project['is_active'],
          'link': '${AppTab.projects.webPath}/${project['id']}',
        },
    ],
    'total': projects.length,
  };
}

/// Clients by company or contact name.
Future<Json> findClients(Json args) async {
  final query = textArg(args, 'query');
  final rows = await api.getList('/clients');
  final clients = rows.where((client) {
    final text = '${client['company_name']} ${client['client_name'] ?? ''}';
    return matchesQuery(text, query);
  }).toList();
  return {
    'clients': [
      for (final client in clients.take(maxResults))
        {
          'company': client['company_name'],
          'contact': client['client_name'],
          'email': client['email'],
          'active': client['is_active'],
          'link': '/workspace/clients-management/${client['id']}',
        },
    ],
    'total': clients.length,
  };
}

/// Notes by title and text, the newest first.
Future<Json> searchNotes(Json args) async {
  final query = {'query': ?textArg(args, 'query')};
  final found = await api.get('/notes/search', query: query);
  return {
    'notes': [
      for (final note in (found['notes'] as List).cast<Json>())
        {
          'title': note['title'],
          'snippet': note['snippet'] ?? '',
          'project': note['project_name'],
          'link': note['project_id'] == null
              ? null
              : '${AppTab.projects.webPath}/${note['project_id']}/notes/${note['id']}',
        },
    ],
    'total': found['total_notes'],
  };
}
