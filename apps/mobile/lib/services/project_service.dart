import 'package:dayflow/models/project.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/services/list_service.dart';

/// The projects (`/projects`).
class ProjectService implements ListService<Project> {
  const ProjectService(this._api);

  final ApiClient _api;

  static Project fromRow(Json row) => Project(
    id: row['id'] as String,
    name: row['name'] as String,
    clientId: row['project_for'] as String?,
    colorHex: row['color_hex'] as String,
    createdAt: DateTime.parse(row['created_at'] as String).toLocal(),
    updatedAt: DateTime.parse(row['updated_at'] as String).toLocal(),
    isActive: row['is_active'] as bool,
  );

  static Json toRow(Project project) => {
    'name': project.name,
    'color_hex': project.colorHex,
    'project_for': project.clientId,
  };

  Future<List<Project>> fetchAll() async =>
      (await _api.rows('/projects')).map(fromRow).toList();

  /// The server puts a new project first.
  @override
  Future<Project> create(Project item) async => _saveStatus(
    fromRow(await _api.row('POST', '/projects', body: toRow(item))),
    item.isActive,
  );

  @override
  Future<Project> update(Project item) async => _saveStatus(
    fromRow(await _api.row('PUT', '/projects/${item.id}', body: toRow(item))),
    item.isActive,
  );

  /// Active or inactive has its own request, sent only when it changed.
  Future<Project> _saveStatus(Project saved, bool isActive) async {
    if (saved.isActive == isActive) return saved;
    final body = {'is_active': isActive};
    return fromRow(
      await _api.row('PATCH', '/projects/${saved.id}', body: body),
    );
  }

  @override
  Future<void> delete(Project item) =>
      _api.row('DELETE', '/projects/${item.id}');
}
