import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:dayflow/services/api_client.dart';

import 'sample_rows.dart';

/// An answer of the fake server.
http.Response jsonAnswer(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status);

/// The rows of the fake server, by path, starting with the sample data.
class FakeTables {
  final _tables = sampleRows();
  int _nextId = 0;

  /// The rows of one path, such as `/tasks`.
  List<Json> table(String path) => _tables[path]!;

  void clear() {
    for (final rows in _tables.values) {
      rows.clear();
    }
  }

  /// What every list path does: read (with filters), add, order, change and
  /// delete.
  http.Response answer(
    String method,
    String path,
    Map<String, String> filters,
    Json body,
  ) {
    final rows = _tables[path];
    if (rows != null && method == 'GET') {
      return jsonAnswer([
        for (final row in rows)
          if (filters.entries.every((f) => row[f.key] == f.value))
            _withNames(path, row),
      ]);
    }
    if (rows != null && method == 'POST') {
      final now = DateTime.now().toUtc().toIso8601String();
      final row = {
        'id': 'new-${_nextId++}',
        'created_at': now,
        'updated_at': now,
        'is_active': true,
        // The real server gets a Google Meet link for an online meeting
        if (body['venue'] == 'online')
          'meet_link': 'https://meet.google.com/new-meet-link',
        ...body,
      };
      rows.add(row);
      return jsonAnswer(_withNames(path, row), 201);
    }
    final cut = path.lastIndexOf('/');
    final id = path.substring(cut + 1);
    final table = _tables[path.substring(0, cut)];
    if (table == null) return jsonAnswer({'error': 'No such path: $path'}, 404);
    if (id == 'order') return _reorder(table, body['ids'] as List<dynamic>);
    final row = table.where((row) => row['id'] == id).firstOrNull;
    if (row == null) return jsonAnswer({'error': 'Not found.'}, 404);
    if (method == 'DELETE') {
      table.remove(row);
      return jsonAnswer({'success': true});
    }
    row.addAll(body);
    return jsonAnswer(_withNames(path.substring(0, cut), row));
  }

  http.Response _reorder(List<Json> table, List<dynamic> ids) {
    table.sort((a, b) => ids.indexOf(a['id']) - ids.indexOf(b['id']));
    return jsonAnswer({'success': true});
  }

  /// A project comes with its client's name, and a task with its project's
  /// name and client, as the real server adds them.
  Json _withNames(String path, Json row) {
    if (path == '/tasks') return withProject(row);
    if (!row.containsKey('project_for')) return row;
    final client = _tables['/clients']!
        .where((client) => client['id'] == row['project_for'])
        .firstOrNull;
    return {...row, 'project_for_label': client?['company_name'] ?? 'Myself'};
  }

  /// A task or activity with its project's name and client.
  Json withProject(Json row) {
    final project = _tables['/projects']!
        .where((project) => project['id'] == row['project_id'])
        .firstOrNull;
    return {
      ...row,
      'project_name': project?['name'],
      'client_id': project?['project_for'],
    };
  }

  /// Edit, react to or delete a chat message.
  http.Response message(String method, String id, Json body) {
    final table = _tables['/activities/messages']!;
    final row = table.firstWhere((row) => row['id'] == id);
    if (method == 'DELETE') {
      table.remove(row);
    } else if (body.containsKey('reaction')) {
      row['${body['raised_by']}_reaction'] = body['reaction'];
    } else {
      row['body'] = body['body'];
      row['edited_at'] = DateTime.now().toUtc().toIso8601String();
    }
    return jsonAnswer(row);
  }
}
