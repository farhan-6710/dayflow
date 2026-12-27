import 'package:dayflow/models/home_tasks.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:material_ui/material_ui.dart' show DateUtils;

/// Get today's tasks, and the nearest overdue and upcoming ones.
Future<HomeTasks> getHomeTasks() async {
  final today = DateUtils.dateOnly(DateTime.now());
  return HomeTasks.fromJson(today, await api.get('/home-tasks'));
}

/// Get the tasks due from [from] to [to], both included.
Future<List<Task>> getTasksBetween(DateTime from, DateTime to) async {
  final query = {
    'from': DateFormatters.isoDate(from),
    'to': DateFormatters.isoDate(to),
  };
  final rows = await api.getList('/tasks', query: query);
  return rows.map(Task.fromJson).toList();
}

/// Get the tasks of a project.
Future<List<Task>> getProjectTasks(String projectId) async {
  final rows = await api.getList('/tasks', query: {'project_id': projectId});
  return rows.map(Task.fromJson).toList();
}

/// Add a task.
Future<void> createTask(Task task) => api.post('/tasks', task.toJson());

/// Change a task.
Future<void> updateTask(Task task) =>
    api.put('/tasks/${task.id}', task.toJson());

/// Delete a task.
Future<void> deleteTask(String id) => api.delete('/tasks/$id');
