import 'package:dayflow/models/todo.dart';
import 'package:dayflow/services/api_client.dart';

/// Get all todos, in their saved order.
Future<List<Todo>> getTodos() async {
  final rows = await api.getList('/todos');
  return rows.map(Todo.fromJson).toList();
}

/// Add a todo, at the top of the list.
Future<void> createTodo(Todo todo) => api.post('/todos', todo.toJson());

/// Change the text of a todo.
Future<void> updateTodo(Todo todo) =>
    api.put('/todos/${todo.id}', todo.toJson());

/// Tick or untick a todo.
Future<void> updateTodoStatus(String id, {required bool isDone}) =>
    api.patch('/todos/$id', {'status': isDone ? 'completed' : 'pending'});

/// Save the order after dragging. [ids] is every id, first to last.
Future<void> reorderTodos(List<String> ids) =>
    api.put('/todos/order', {'ids': ids});

/// Delete a todo.
Future<void> deleteTodo(String id) => api.delete('/todos/$id');
