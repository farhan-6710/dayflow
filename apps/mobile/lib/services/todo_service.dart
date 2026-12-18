import 'package:dayflow/models/todo.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/services/list_service.dart';
import 'package:dayflow/services/work_item_mapping.dart';

/// The dashboard todos (`/todos`), in their saved order.
class TodoService implements ListService<Todo> {
  const TodoService(this._api);

  final ApiClient _api;

  Future<List<Todo>> fetchAll() async =>
      (await _api.rows('/todos')).map(WorkItemMapping.todoFromRow).toList();

  /// The server puts a new todo first.
  @override
  Future<Todo> create(Todo item) async => WorkItemMapping.todoFromRow(
    await _api.row('POST', '/todos', body: WorkItemMapping.todoToRow(item)),
  );

  /// The text and the tick are saved by two requests, as on web.
  @override
  Future<Todo> update(Todo item) async {
    final path = '/todos/${item.id}';
    final body = WorkItemMapping.todoToRow(item);
    final saved = WorkItemMapping.todoFromRow(
      await _api.row('PUT', path, body: body),
    );
    if (saved.done == item.done) return saved;
    final status = {'status': item.done ? 'completed' : 'pending'};
    return WorkItemMapping.todoFromRow(
      await _api.row('PATCH', path, body: status),
    );
  }

  @override
  Future<void> delete(Todo item) => _api.row('DELETE', '/todos/${item.id}');

  Future<void> reorder(List<String> ids) =>
      _api.row('PUT', '/todos/order', body: {'ids': ids});
}
