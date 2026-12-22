import 'package:dayflow/features/assistant/tools/assistant_tool_helpers.dart';
import 'package:dayflow/services/api_client.dart';

const _snippetLength = 160;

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
          'link': '$projectsPath/${project['id']}',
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
  final query = textArg(args, 'query');
  // Both at the same time
  final (notes, projects) = await (
    api.getList('/notes'),
    api.getList('/projects'),
  ).wait;
  final names = {for (final p in projects) p['id']: p['name']};
  final found = notes.where((note) {
    final text = '${note['title']} ${note['body'] ?? ''}';
    return matchesQuery(text, query);
  }).toList();
  found.sort((a, b) => '${b['updated_at']}'.compareTo('${a['updated_at']}'));
  return {
    'notes': [
      for (final note in found.take(maxResults))
        {
          'title': note['title'],
          'snippet': _snippet('${note['body'] ?? ''}'),
          'project': names[note['project_id']],
          'link': note['project_id'] == null
              ? null
              : '$projectsPath/${note['project_id']}/notes/${note['id']}',
        },
    ],
    'total': found.length,
  };
}

String _snippet(String body) =>
    body.length <= _snippetLength ? body : body.substring(0, _snippetLength);
