import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:dayflow/models/task.dart';
import 'package:dayflow/services/db.dart';
import 'package:dayflow/services/work_item_mapping.dart';
import 'package:dayflow/utils/date_formatters.dart';

/// Reads and writes the signed-in user's `tasks` rows, as web does
/// (`services/tasksService.ts`). RLS limits every call to their own rows.
class TaskService {
  SupabaseClient get _client => Supabase.instance.client;

  String get _userId {
    final user = _client.auth.currentUser;
    if (user == null) throw const AuthException('You are signed out.');
    return user.id;
  }

  Future<List<Task>> fetchAll() async {
    final rows = await _client
        .from(Db.tasks)
        .select(Db.taskColumns)
        .eq('user_id', _userId)
        .order('due_date', ascending: true)
        .order('sort_order', ascending: true)
        .order('created_at', ascending: false);
    return rows.map(WorkItemMapping.taskFromRow).toList();
  }

  /// A new task goes to the top of its day, as on web: one below the
  /// lowest `sort_order` that day, so no other row changes.
  Future<Task> create(Task task) async {
    final date = task.date;
    var top = _client
        .from(Db.tasks)
        .select('sort_order')
        .eq('user_id', _userId);
    top = date == null
        ? top.isFilter('due_date', null)
        : top.eq('due_date', DateFormatters.isoDate(date));
    final topRows = await top.order('sort_order', ascending: true).limit(1);
    final topOrder = topRows.isEmpty ? 1 : topRows.first['sort_order'] as int;
    final row = await _client
        .from(Db.tasks)
        .insert({
          ...WorkItemMapping.taskToRow(task),
          'user_id': _userId,
          'priority': 'medium',
          'sort_order': topOrder - 1,
        })
        .select(Db.taskColumns)
        .single();
    return WorkItemMapping.taskFromRow(row);
  }

  Future<Task> update(Task task) async {
    final row = await _client
        .from(Db.tasks)
        .update(WorkItemMapping.taskToRow(task))
        .eq('id', task.id)
        .select(Db.taskColumns)
        .single();
    return WorkItemMapping.taskFromRow(row);
  }

  Future<void> delete(String id) =>
      _client.from(Db.tasks).delete().eq('id', id);
}
