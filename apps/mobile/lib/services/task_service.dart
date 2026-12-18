import 'package:dayflow/models/task.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/services/list_service.dart';
import 'package:dayflow/services/work_item_mapping.dart';

/// The calendar tasks (`/tasks`).
class TaskService implements ListService<Task> {
  const TaskService(this._api);

  final ApiClient _api;

  Future<List<Task>> fetchAll() async =>
      (await _api.rows('/tasks')).map(WorkItemMapping.taskFromRow).toList();

  /// The server puts a new task at the top of its day.
  @override
  Future<Task> create(Task item) async => WorkItemMapping.taskFromRow(
    await _api.row('POST', '/tasks', body: WorkItemMapping.taskToRow(item)),
  );

  @override
  Future<Task> update(Task item) async => WorkItemMapping.taskFromRow(
    await _api.row(
      'PUT',
      '/tasks/${item.id}',
      body: WorkItemMapping.taskToRow(item),
    ),
  );

  @override
  Future<void> delete(Task item) => _api.row('DELETE', '/tasks/${item.id}');
}
