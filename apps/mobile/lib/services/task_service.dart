import 'package:dayflow/models/task.dart';
import 'package:dayflow/services/api_client.dart';

/// Get all tasks.
Future<List<Task>> getTasks() async {
  final rows = await api.getList('/tasks');
  return rows.map(Task.fromJson).toList();
}

/// Add a task.
Future<void> createTask(Task task) => api.post('/tasks', task.toJson());

/// Change a task.
Future<void> updateTask(Task task) =>
    api.put('/tasks/${task.id}', task.toJson());

/// Delete a task.
Future<void> deleteTask(String id) => api.delete('/tasks/$id');
