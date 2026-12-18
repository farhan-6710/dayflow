import 'package:dayflow/models/reference_link.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/services/list_service.dart';

/// The reference links of a project (`/project-links`).
class LinkService implements ListService<ReferenceLink> {
  const LinkService(this._api);

  final ApiClient _api;

  static ReferenceLink fromRow(Json row) => ReferenceLink(
    id: row['id'] as String,
    projectId: row['project_id'] as String,
    url: row['url'] as String,
    label: row['label'] as String? ?? '',
  );

  static Json toRow(ReferenceLink link) => {
    'project_id': link.projectId,
    'url': link.url,
    'label': link.label.isEmpty ? null : link.label,
  };

  Future<List<ReferenceLink>> fetchFor(String projectId) async =>
      (await _api.rows(
        '/project-links',
        query: {'project_id': projectId},
      )).map(fromRow).toList();

  @override
  Future<ReferenceLink> create(ReferenceLink item) async =>
      fromRow(await _api.row('POST', '/project-links', body: toRow(item)));

  @override
  Future<ReferenceLink> update(ReferenceLink item) async => fromRow(
    await _api.row('PUT', '/project-links/${item.id}', body: toRow(item)),
  );

  @override
  Future<void> delete(ReferenceLink item) =>
      _api.row('DELETE', '/project-links/${item.id}');
}
