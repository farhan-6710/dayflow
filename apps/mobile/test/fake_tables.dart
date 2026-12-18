import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:dayflow/services/session_store.dart';

import 'sample_rows.dart';

/// An answer of the fake server.
http.Response jsonAnswer(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status);

/// The rows of the fake server, by path, starting with the sample data.
class FakeTables {
  final _tables = sampleRows();
  int _nextId = 0;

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
          if (filters.entries.every((f) => row[f.key] == f.value)) row,
      ]);
    }
    if (rows != null && method == 'POST') {
      final now = DateTime.now().toUtc().toIso8601String();
      final row = {
        'id': 'new-${_nextId++}',
        'created_at': now,
        'updated_at': now,
        'is_active': true,
        'portal_enabled': false,
        ...body,
      };
      rows.add(row);
      return jsonAnswer(row, 201);
    }
    final cut = path.lastIndexOf('/');
    final id = path.substring(cut + 1);
    final table = _tables[path.substring(0, cut)];
    if (table == null) return jsonAnswer({'error': 'No such path: $path'}, 404);
    if (id == 'order') return jsonAnswer({'success': true});
    final row = table.where((row) => row['id'] == id).firstOrNull;
    if (row == null) return jsonAnswer({'error': 'Not found.'}, 404);
    if (method == 'DELETE') {
      table.remove(row);
    } else {
      row.addAll(body);
      row['updated_at'] = DateTime.now().toUtc().toIso8601String();
    }
    return jsonAnswer(row);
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

  Iterable<Json> get sharedProjects => _tables['/projects']!.where(
    (project) => project['project_for'] == 'c2' && project['is_active'] == true,
  );

  Set<Object?> scope(Uri url) {
    final projectId = url.queryParameters['project_id'];
    if (projectId != null) return {projectId};
    final clientId = url.queryParameters['client_id'];
    return {
      for (final project in _tables['/projects']!)
        if (project['project_for'] == clientId) project['id'],
    };
  }

  Json activities(Set<Object?> projectIds) => {
    for (final kind in ['tasks', 'meetings'])
      kind: [
        for (final row in _tables['/activities/$kind']!)
          if (projectIds.contains(row['project_id'])) row,
      ],
  };

  int openCount(String path) =>
      _tables[path]!.where((row) => row['status'] != 'completed').length;
}
