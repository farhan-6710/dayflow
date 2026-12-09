import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:dayflow/models/todo.dart';
import 'package:dayflow/services/db.dart';
import 'package:dayflow/services/work_item_mapping.dart';

/// Reads and writes the signed-in user's `todos` rows, as web does
/// (`services/todosService.ts`). The list order is `sort_order`. Note:
/// supabase-dart sorts descending unless `ascending: true` is passed.
class TodoService {
  SupabaseClient get _client => Supabase.instance.client;

  String get _userId {
    final user = _client.auth.currentUser;
    if (user == null) throw const AuthException('You are signed out.');
    return user.id;
  }

  Future<List<Todo>> fetchAll() async {
    final rows = await _client
        .from(Db.todos)
        .select(Db.todoColumns)
        .eq('user_id', _userId)
        .order('sort_order', ascending: true)
        // Ties: oldest first, as web sorts them.
        .order('created_at', ascending: true);
    return rows.map(WorkItemMapping.todoFromRow).toList();
  }

  /// Saves a new todo; the caller puts it first and calls [reorder].
  Future<Todo> create(Todo todo) async {
    final row = await _client
        .from(Db.todos)
        .insert({
          ...WorkItemMapping.todoToRow(todo),
          'user_id': _userId,
          'sort_order': 1,
        })
        .select(Db.todoColumns)
        .single();
    return WorkItemMapping.todoFromRow(row);
  }

  Future<Todo> update(Todo todo) async {
    final row = await _client
        .from(Db.todos)
        .update(WorkItemMapping.todoToRow(todo))
        .eq('id', todo.id)
        .select(Db.todoColumns)
        .single();
    return WorkItemMapping.todoFromRow(row);
  }

  /// Numbers the todos 1, 2, 3… in [orderedIds] order, as web does.
  Future<void> reorder(List<String> orderedIds) => Future.wait([
    for (final (index, id) in orderedIds.indexed)
      _client.from(Db.todos).update({'sort_order': index + 1}).eq('id', id),
  ]);

  Future<void> delete(String id) =>
      _client.from(Db.todos).delete().eq('id', id);
}
